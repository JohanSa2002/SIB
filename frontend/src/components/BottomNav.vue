<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'

const router = useRouter()
const route = useRoute()
const { t } = useI18n()

const navItems = [
  { name: 'home', path: '/home', icon: 'home' },
  { name: 'map', path: '/map', icon: 'map' },
  { name: 'schedules', path: '/schedules', icon: 'schedule' },
  { name: 'discover', path: '/discover', icon: 'explore' },
  { name: 'taxi', path: '/transporte', icon: 'directions_bus' }
]

const isNavigating = ref(false)
const optimisticActivePath = ref('')

const navigateTo = async (path: string) => {
  if (route.path === path) return
  if (isNavigating.value) return
  
  // Instant visual feedback
  optimisticActivePath.value = path
  
  try {
    isNavigating.value = true
    await router.push(path)
  } catch (e: any) {
    if (e?.name !== 'NavigationDuplicated') {
      console.error('SIBU | Error de navegación en el menú inferior:', e)
    }
    // Revert on error
    optimisticActivePath.value = ''
  } finally {
    optimisticActivePath.value = ''
    // Ultra-short lock to avoid mechanical double-taps only
    setTimeout(() => { isNavigating.value = false }, 50)
  }
}

const isActive = (path: string) => {
  if (optimisticActivePath.value) {
    return optimisticActivePath.value === path
  }
  return route.path === path || route.path.startsWith(path + '/')
}

// Scroll detection logic
const isVisible = ref(true)
let lastScrollPosition = 0

const handleScroll = () => {
  const currentScrollPosition = window.pageYOffset || document.documentElement.scrollTop
  if (currentScrollPosition < 0) return // For iOS elastic scroll
  
  if (Math.abs(currentScrollPosition - lastScrollPosition) < 10) return
  
  isVisible.value = currentScrollPosition < lastScrollPosition || currentScrollPosition < 50
  lastScrollPosition = currentScrollPosition
}

onMounted(() => {
  window.addEventListener('scroll', handleScroll, { passive: true })
})

onUnmounted(() => {
  window.removeEventListener('scroll', handleScroll)
})
</script>

<template>
  <nav class="bottom-nav" :class="{ 'nav-hidden': !isVisible }">
    <div 
      v-for="item in navItems" 
      :key="item.name"
      class="nav-item"
      :class="{ active: isActive(item.path) }"
      @click.stop="navigateTo(item.path)"
    >
      <span class="material-icons notranslate" translate="no">{{ item.icon }}</span>
      <span class="nav-label">{{ t('navigation.' + item.name) }}</span>
    </div>
  </nav>
</template>

<style scoped>
.bottom-nav {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  height: calc(70px + var(--safe-area-bottom));
  background: var(--header-bg);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border-top: 1px solid var(--border-color);
  display: flex;
  justify-content: space-around;
  align-items: center;
  padding-bottom: var(--safe-area-bottom);
  z-index: 1000;
  box-shadow: 0 -10px 30px rgba(0,0,0,0.3);
  /* Curva tipo drawer de iOS: arranca rápido, se asienta suave */
  transition: transform var(--dur-slow) var(--ease-drawer);
  will-change: transform;
}

.nav-hidden {
  transform: translateY(100%);
}

.nav-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
  color: var(--text-secondary);
  cursor: pointer;
  transition: color 150ms ease, background 150ms ease, transform 150ms var(--ease-out);
  padding: 8px 12px;
  border-radius: 16px;
  flex: 1;
  -webkit-tap-highlight-color: transparent;
}

/* Feedback de pulsación: la interfaz "escucha" el toque */
.nav-item:active {
  transform: scale(0.94);
}

.nav-item.active:active {
  transform: translateY(-4px) scale(0.94);
}

@media (hover: hover) and (pointer: fine) {
  .nav-item:hover {
    background: var(--hover-bg);
  }
}

.nav-item.active {
  color: var(--accent-text);
  transform: translateY(-4px);
}

.material-icons {
  font-size: 26px;
  transition: transform 150ms var(--ease-out);
}

.nav-item.active .material-icons {
  transform: scale(1.1);
}

.nav-label {
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: -0.01em;
}

@media (prefers-reduced-motion: reduce) {
  .bottom-nav,
  .nav-item,
  .material-icons {
    transition-property: color, background, opacity;
  }
}

@media (min-width: 900px) {
  .bottom-nav {
    left: 50%;
    right: auto;
    width: 600px;
    bottom: 24px;
    border-radius: 24px;
    border: 1px solid var(--border-color);
    box-shadow: 0 20px 50px rgba(0,0,0,0.4);
    height: 80px;
    padding: 0 20px;
    /* En desktop no la ocultamos para mantener la UX de cursor */
    transform: translateX(-50%);
  }

  .nav-hidden {
    transform: translate(-50%, 150%);
  }

  .nav-item {
    border-radius: 12px;
  }
}
</style>
