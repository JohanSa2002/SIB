<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { RouterView, useRoute } from "vue-router";
import { useI18n } from 'vue-i18n'
import MainLayout from "./components/layouts/MainLayout.vue";
import { useThemeStore } from './stores/theme'
import { useAuthStore } from './stores/auth'
import { useFavoritesStore } from './stores/favorites'
import { analyticsService } from '@/services/analyticsService'
import { supabase } from '@/supabase'
import { useGoogleMaps } from '@/composables/useGoogleMaps'
// useFavoritesStore ya importado arriba (línea 8)
import { useRegisterSW } from 'virtual:pwa-register/vue'

// Initialize theme store
const route = useRoute()
const { locale } = useI18n()
const themeStore = useThemeStore()
const authStore = useAuthStore()
const favoritesStore = useFavoritesStore()
const { loadMaps } = useGoogleMaps()

const { needRefresh, updateServiceWorker } = useRegisterSW()
const reloadPWA = () => {
  updateServiceWorker(true)
}

const isLandingPage = computed(() => route.name === 'landing')
const isSplashScreen = computed(() => route.name === 'splash')
const isAuthScreen = computed(() => {
  return route.path === '/login' || route.path === '/register' || route.name === 'auth'
})

const isReconnecting = ref(false)

let lastHiddenAt: number | null = null
let refocusDebounceTimer: ReturnType<typeof setTimeout> | null = null

async function dispatchRefocus(reason: string) {
  // Debounce: no disparar dos eventos seguidos en menos de 1 segundo
  if (refocusDebounceTimer) return
  refocusDebounceTimer = setTimeout(() => { refocusDebounceTimer = null }, 1000)
  console.log(`SIB | App.vue dispatching auth check and refocus — motivo: ${reason}`)

  // 🛡 HIGIENE TRANSACCIONAL: Solo verificamos sesión si el usuario estaba logueado.
  // Si Guest, omitimos el Refresh para no fallar
  if (authStore.isAuthenticated) {
    console.log(`SIB | Verificando sanidad de sesión Supabase...`)
    const timeoutMs = 5000

    const refreshWithTimeout = Promise.race([
      supabase.auth.getSession(), // Usa caché interno si el token no ha expirado, previene delays innecesarios HTTP de 1-3 segundos
      new Promise((_, reject) =>
        setTimeout(() => reject(new Error("Auth refresh timeout")), timeoutMs)
      )
    ])

    try {
      await refreshWithTimeout
    } catch (err: any) {
      console.warn("SIB | Error al verificar sesión en refocus (timeout o red).", err)
      // FIX CRÍTICO: Si el error es de timeout (5s), la persona estaba eligiendo ruta o 
      // subiendo archivo y la red tardó. NUNCA expulsarla automáticamente en timeout. 
      // El caché local de Supabase ya mantiene su sesión válida bajo el capó.
      if (err.message === "Auth refresh timeout") {
        console.log("SIB | Ignorando timeout, manteniendo sesión optimista.")
      } else {
        // Solo si hay un error real de Auth (sesión vencida rechazada por Supabase)
        // se cierra sesión, pero no haremos signOut agresivo sin confirmar.
      }
    }
  }

  // Una vez que sabemos que la autenticación está sana (o no era relevante), enviamos señal a la UI
  window.dispatchEvent(new CustomEvent('app-refocus'))
}

/**
 * 🔧 FIX ARQUITECTURA: Resetear todos los isLoading antes de refocus.
 * Se despacha el evento para que el Plugin global de Pinia limpie los spinners.
 */
function forceResetAllLoadingStates() {
  window.dispatchEvent(new CustomEvent('app-reset-loading'))
}

async function handleVisibilityChange() {
  if (document.visibilityState === 'hidden') {
    lastHiddenAt = Date.now()
    return
  }
  if (document.visibilityState === 'visible' && lastHiddenAt !== null) {
    const secondsAway = (Date.now() - lastHiddenAt) / 1000
    // Umbral bajo (1 s) para capturar retornos rápidos desde Google Maps / links externos
    if (secondsAway > 1) {
      // Reset de loading states: solo si estuvo más de 3s (suficiente para que
      // el OS congele el JS thread y los fetch queden colgados)
      if (secondsAway > 3) {
        forceResetAllLoadingStates()
        isReconnecting.value = true
      }
      await dispatchRefocus(`visibilitychange tras ${secondsAway.toFixed(1)}s`)
      isReconnecting.value = false
    }
    lastHiddenAt = null
  }
}

// Fallback: 'pageshow' se dispara al volver desde el bfcache (back-forward cache)
// Muy común en Safari/iOS cuando se abre un link externo y se regresa
async function handlePageShow(event: PageTransitionEvent) {
  if (event.persisted) {
    // La página fue restaurada desde bfcache — siempre necesita refocus
    forceResetAllLoadingStates()
    isReconnecting.value = true
    await dispatchRefocus('pageshow persisted (bfcache)')
    isReconnecting.value = false
  }
}

// Fallback: 'focus' en window cubre casos donde visibilitychange no se dispara
// (algunos navegadores Android al volver de otra app)
let windowFocusTimer: ReturnType<typeof setTimeout> | null = null
async function handleWindowFocus() {
  // Solo si la pestaña estuvo oculta antes
  if (lastHiddenAt !== null) {
    const secondsAway = (Date.now() - lastHiddenAt) / 1000
    if (secondsAway > 1) {
      if (secondsAway > 3) {
        forceResetAllLoadingStates()
        isReconnecting.value = true
      }
      await dispatchRefocus(`window focus tras ${secondsAway.toFixed(1)}s`)
      isReconnecting.value = false
    }
    lastHiddenAt = null
  }
}

onMounted(() => {
  themeStore.applyTheme()
  analyticsService.logEvent({
    event_name: 'app_open',
    properties: { language: locale.value }
  })
  document.addEventListener('visibilitychange', handleVisibilityChange)
  window.addEventListener('pageshow', handlePageShow)
  window.addEventListener('focus', handleWindowFocus)

  // Precarga de Google Maps en tiempo idle: mantiene el ahorro de ~3s en MapView
  // sin competir por ancho de banda/CPU con el render inicial de la ruta actual.
  // Nunca se precarga en landing/splash/auth: esas pantallas no usan mapa y no
  // deben pagar los ~360 KB del SDK (ticket A1 del plan de landing).
  if (route.name === 'map') {
    loadMaps()
  } else if (!isLandingPage.value && !isSplashScreen.value && !isAuthScreen.value) {
    if ('requestIdleCallback' in window) {
      window.requestIdleCallback(() => loadMaps(), { timeout: 4000 })
    } else {
      setTimeout(() => loadMaps(), 2000)
    }
  }
})

// Cargar favoritos cuando Supabase confirme la sesión (puede ser después de onMounted)
// immediate:true cubre el caso donde la sesión ya está lista al arrancar
const stopFavWatcher = watch(
  () => authStore.isAuthenticated,
  (authenticated) => {
    if (authenticated && favoritesStore.favorites.length === 0 && !favoritesStore.isLoading) {
      favoritesStore.loadFavorites()
      stopFavWatcher() // Solo necesitamos cargarlo una vez al inicio
    }
  },
  { immediate: true }
)

onUnmounted(() => {
  document.removeEventListener('visibilitychange', handleVisibilityChange)
  window.removeEventListener('pageshow', handlePageShow)
  window.removeEventListener('focus', handleWindowFocus)
  if (refocusDebounceTimer) clearTimeout(refocusDebounceTimer)
  if (windowFocusTimer) clearTimeout(windowFocusTimer)
})
</script>

<template>
  <div v-if="needRefresh" class="pwa-update-toast">
    <p>¡Nueva versión disponible!</p>
    <button @click="reloadPWA">Actualizar ahora</button>
  </div>

  <!-- Overlay de reconexión al volver del background (teléfono apagado / suspendido) -->
  <Transition name="reconnect">
    <div v-if="isReconnecting" class="reconnect-overlay">
      <div class="reconnect-content">
        <img src="/icono.png" alt="SIBU" class="reconnect-logo" />
        <div class="reconnect-spinner"></div>
        <p class="reconnect-label">Reconectando...</p>
      </div>
    </div>
  </Transition>

  <MainLayout v-if="!isSplashScreen && !isAuthScreen && !isLandingPage">
    <RouterView v-slot="{ Component }">
      <Transition name="page" mode="out-in">
        <KeepAlive include="PromoterDashboard">
          <component :is="Component" />
        </KeepAlive>
      </Transition>
    </RouterView>
  </MainLayout>
  <RouterView v-else />
</template>

<style>
@import url('https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@300;400;500;600;700&display=swap');

:root {
  /* Common Variables */
  --safe-area-top: env(safe-area-inset-top, 0px);
  --safe-area-bottom: env(safe-area-inset-bottom, 0px);
  --font-family: 'Space Grotesk', system-ui, -apple-system, sans-serif;

  /* Motion tokens — curvas fuertes (las de CSS por defecto son demasiado débiles).
     Nota: --ease-out / --ease-in-out también sobrescriben el tema de Tailwind v4,
     así que las utilidades `ease-out` / `ease-in-out` usan estas mismas curvas. */
  --ease-out: cubic-bezier(0.23, 1, 0.32, 1);       /* entradas, salidas, interacciones */
  --ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);   /* elementos que se mueven en pantalla */
  --ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);    /* sheets / barras tipo iOS */
  --dur-press: 160ms;   /* feedback de pulsación */
  --dur-fast: 150ms;    /* salidas, dropdowns pequeños */
  --dur-base: 200ms;    /* entradas, modales */
  --dur-slow: 280ms;    /* drawers, sheets */
}

/* DARK THEME (Default & .dark) */
:root, 
html.dark {
  --bg-primary: #0f172a;
  --bg-secondary: #020617;
  --text-primary: #f8fafc;
  --text-secondary: #94a3b8;
  --border-color: rgba(255, 255, 255, 0.1);
  --shadow: 0 20px 50px rgba(0, 0, 0, 0.5);
  
  --header-bg: rgba(15, 23, 42, 0.8);
  --header-text: #ffffff;
  
  --card-bg: rgba(30, 41, 59, 0.7);
  --hover-bg: rgba(254, 231, 21, 0.08); /* SIBU Gold hint on hover */
  --active-bg: rgba(254, 231, 21, 0.15);
  --active-color: #fee715;
  --accent-color: #fee715;
  --accent-hover: #fde047;
  /* Brand yellow read as text/icon color directly on --bg/--card (not as a filled background).
     Same as --active-color here because dark backgrounds already give it plenty of contrast. */
  --accent-text: #fee715;
  /* Semantic accents: danger is reserved for destructive/session-ending actions (e.g. logout);
     support is a calm, non-alarming accent for neutral support actions (e.g. send report). */
  --danger-color: #ef4444;
  --danger-rgb: 239, 68, 68;
  --support-color: #60a5fa;

  --glass-bg: rgba(15, 23, 42, 0.6);
  --glass-border: rgba(254, 231, 21, 0.2);
}

/* LIGHT THEME */
html.light-theme {
  --bg-primary: #f0f4f8;
  --bg-secondary: #ffffff;
  --text-primary: #0f172a;
  --text-secondary: #475569;
  --border-color: rgba(15, 23, 42, 0.1);
  --header-bg: rgba(255, 255, 255, 0.85);
  --header-text: #0f172a;
  --card-bg: rgba(255, 255, 255, 0.95);
  --hover-bg: rgba(254, 231, 21, 0.08);
  --glass-bg: rgba(255, 255, 255, 0.8);
  --glass-border: rgba(254, 231, 21, 0.2);
  --shadow: 0 15px 40px rgba(15, 23, 42, 0.1);
  --active-bg: rgba(254, 231, 21, 0.15);
  --active-color: #fee715;
  --accent-color: #fee715;
  /* Brand yellow fails contrast as text/icon color on light backgrounds (~2:1).
     Darkened, same-hue gold for text/borders/icons; --active-color stays bright yellow for filled backgrounds. */
  --accent-text: #705a00;
  /* Same danger/support red-flag pair as dark theme, darkened for AA contrast on light backgrounds. */
  --danger-color: #dc2626;
  --danger-rgb: 220, 38, 38;
  --support-color: #2563eb;
}

html,
body {
  margin: 0;
  padding: 0;
  width: 100%;
  min-height: 100vh;
  overflow-x: hidden;
  background-color: var(--bg-primary);
  color: var(--text-primary);
  transition: background-color 300ms ease;
  font-family: var(--font-family);
  letter-spacing: -0.02em;
}

body {
  -webkit-font-smoothing: antialiased;
}

#app {
  width: 100%;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

/* PWA Update Toast */
.pwa-update-toast {
  position: fixed;
  bottom: 2rem;
  right: 2rem;
  background: var(--active-color);
  color: #000;
  padding: 1rem 1.5rem;
  border-radius: 1rem;
  z-index: 9999;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  box-shadow: 0 10px 25px rgba(254, 231, 21, 0.4);
  font-weight: 600;
  animation: slideInUp 250ms var(--ease-out) both;
}

.pwa-update-toast p {
  margin: 0;
  font-size: 0.95rem;
}

.pwa-update-toast button {
  background: #000;
  color: #fff;
  border: none;
  padding: 0.5rem 1rem;
  border-radius: 0.5rem;
  font-weight: 700;
  cursor: pointer;
  transition: transform var(--dur-press) var(--ease-out);
}

@media (hover: hover) and (pointer: fine) {
  .pwa-update-toast button:hover {
    transform: scale(1.03);
  }
}

.pwa-update-toast button:active {
  transform: scale(0.97);
}

@keyframes slideInUp {
  from { opacity: 0; transform: translateY(100%); }
  to { opacity: 1; transform: translateY(0); }
}

/* Global Utilities */
.glass-effect {
  background: var(--glass-bg);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid var(--glass-border);
}

.gradient-text {
  background: linear-gradient(135deg, #fee715 0%, #facc15 100%);
  -webkit-background-clip: text;
  background-clip: text;
  -webkit-text-fill-color: transparent;
}

/* App Transition — se navega decenas de veces al día con mode="out-in":
   salida casi instantánea (solo opacidad) y entrada corta con ease-out. */
.page-enter-active {
  transition: opacity var(--dur-base) var(--ease-out), transform var(--dur-base) var(--ease-out);
}

.page-leave-active {
  transition: opacity 100ms ease-out;
}

.page-enter-from {
  opacity: 0;
  transform: translateY(6px);
}

.page-leave-to {
  opacity: 0;
}

@media (prefers-reduced-motion: reduce) {
  .page-enter-from,
  .page-leave-to {
    transform: none;
  }
  .pwa-update-toast {
    animation-name: fadeIn;
  }
}

@keyframes fadeIn {
  from { opacity: 0; }
}

::-webkit-scrollbar {
  width: 5px;
}
::-webkit-scrollbar-track {
  background: transparent;
}
::-webkit-scrollbar-thumb {
  background: var(--border-color);
  border-radius: 10px;
}
@media (hover: hover) and (pointer: fine) {
  ::-webkit-scrollbar-thumb:hover {
    background: var(--active-color);
  }
}

/* Reconnect overlay */
.reconnect-overlay {
  position: fixed;
  inset: 0;
  background: #101820;
  z-index: 99999;
  display: flex;
  align-items: center;
  justify-content: center;
}

.reconnect-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 24px;
}

.reconnect-logo {
  width: 96px;
  height: 96px;
  object-fit: contain;
}

.reconnect-spinner {
  width: 32px;
  height: 32px;
  border: 3px solid rgba(254, 231, 21, 0.25);
  border-top-color: #fee715;
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

.reconnect-label {
  color: rgba(255, 255, 255, 0.6);
  font-size: 14px;
  margin: 0;
}

.reconnect-enter-active {
  transition: opacity 0.15s ease;
}
.reconnect-leave-active {
  transition: opacity 0.4s ease;
}
.reconnect-enter-from,
.reconnect-leave-to {
  opacity: 0;
}
</style>
