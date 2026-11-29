<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const { t } = useI18n()
const authStore = useAuthStore()
const errorMessage = ref('')

let poll: ReturnType<typeof setInterval> | null = null
let timeout: ReturnType<typeof setTimeout> | null = null

async function redirectByRole() {
  await authStore.ensureProfile()
  const role = (authStore.role || 'PASSENGER').toUpperCase()
  if (role === 'ADMIN') router.replace('/admin')
  else if (role === 'DRIVER') router.replace('/driver')
  else if (role === 'PROMOTER') router.replace('/promoter')
  else router.replace('/home')
}

function stopWaiting() {
  if (poll) clearInterval(poll)
  if (timeout) clearTimeout(timeout)
}

onMounted(() => {
  const params = new URLSearchParams(window.location.search)
  const oauthError = params.get('error_description') || params.get('error')
  if (oauthError) {
    errorMessage.value = oauthError
    return
  }

  if (authStore.isAuthenticated) {
    redirectByRole()
    return
  }

  // Supabase aún está procesando el hash/código de la redirección de Google;
  // esperamos a que onAuthStateChange (en el store) reciba SIGNED_IN.
  poll = setInterval(() => {
    if (authStore.isAuthenticated) {
      stopWaiting()
      redirectByRole()
    }
  }, 200)

  timeout = setTimeout(() => {
    stopWaiting()
    if (!authStore.isAuthenticated) {
      errorMessage.value = t('auth.invalidCreds')
    }
  }, 10000)
})

onUnmounted(stopWaiting)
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
