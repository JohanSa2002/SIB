<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { useAuthStore } from '@/stores/auth'
import { supabase } from '@/supabase'

const router = useRouter()
const { t } = useI18n()
const authStore = useAuthStore()
const errorMessage = ref('')

function redirectByRole() {
  const role = (authStore.role || 'PASSENGER').toUpperCase()
  if (role === 'ADMIN') router.replace('/admin')
  else if (role === 'DRIVER') router.replace('/driver')
  else if (role === 'PROMOTER') router.replace('/promoter')
  else router.replace('/home')
}

// Distingue el motivo real del fallo en vez de mostrar siempre
// "credenciales inválidas" para cualquier error de OAuth.
function describeExchangeError(error: any): string {
  // El code_verifier de PKCE se guardó en localStorage al iniciar el login,
  // en el mismo origen. Si no aparece, casi siempre es porque el navegador
  // limpió el storage (privado/incógnito) o el link se abrió en otro
  // dispositivo/perfil — típico en el salto PWA→Safari→PWA de iOS.
  if (error?.code === 'pkce_code_verifier_not_found') {
    return t('auth.oauthDifferentContext')
  }
  return t('auth.oauthExchangeFailed')
}

onMounted(async () => {
  const params = new URLSearchParams(window.location.search)
  const oauthError = params.get('error_description') || params.get('error')
  const code = params.get('code')

  // El `code` de PKCE es de un solo uso: limpiamos la query string de inmediato
  // para que una recarga o un "atrás" del navegador no intente reenviarlo.
  if (code || oauthError) {
    window.history.replaceState({}, '', window.location.pathname)
  }

  if (oauthError) {
    console.warn('SIB | OAuth callback error:', oauthError)
    errorMessage.value = oauthError === 'access_denied'
      ? t('auth.oauthCancelled')
      : t('auth.oauthExchangeFailed')
    return
  }

  if (!code) {
    // Sin `code`: puede ser una sesión ya restaurada (recarga de esta ruta con
    // sesión viva) o una visita directa/inválida a /auth/callback.
    if (authStore.isAuthenticated) {
      redirectByRole()
    } else {
      errorMessage.value = t('auth.callbackMissingCode')
    }
    return
  }

  try {
    // exchangeCodeForSession() espera internamente a que termine el listener
    // onAuthStateChange del store (incluida la carga de perfil) antes de
    // resolver, así que aquí authStore.userSession/userProfile ya están listos
    // — no hace falta poll ni timers para "esperar" a que la sesión aparezca.
    const { data, error } = await supabase.auth.exchangeCodeForSession(code)

    if (error) {
      console.error('SIB | exchangeCodeForSession error:', error.name, error.code)
      errorMessage.value = describeExchangeError(error)
      return
    }

    if (!data.session) {
      errorMessage.value = t('auth.oauthExchangeFailed')
      return
    }

    redirectByRole()
  } catch (err: any) {
    console.error('SIB | OAuth callback unexpected error:', err?.message)
    errorMessage.value = t('auth.callbackUnexpectedError')
  }
})
</script>

<template>
  <div class="callback-page">
    <div v-if="!errorMessage" class="loader-wrap">
      <span class="loader-ring"></span>
      <p>{{ t('auth.loggingIn') }}</p>
    </div>
    <div v-else class="error-wrap">
      <span class="material-icons notranslate" translate="no">error_outline</span>
      <p>{{ errorMessage }}</p>
      <button class="retry-btn" @click="router.replace('/login')">{{ t('auth.loginLink') }}</button>
    </div>
  </div>
</template>

<style scoped>
.callback-page {
  min-height: 100vh;
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #101820;
  color: #fff;
}

.loader-wrap,
.error-wrap {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  text-align: center;
  padding: 2rem;
}

.loader-ring {
  width: 2.5rem;
  height: 2.5rem;
  border: 3px solid rgba(255, 255, 255, 0.15);
  border-top-color: var(--accent-text, #fee715);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.error-wrap .material-icons {
  font-size: 2.5rem;
  color: #fb7185;
}

.retry-btn {
  background: var(--active-color, #fee715);
  color: #101820;
  border: none;
  border-radius: 1rem;
  padding: 0.75rem 1.5rem;
  font-weight: 800;
  cursor: pointer;
}
</style>
