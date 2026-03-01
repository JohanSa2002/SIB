<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { useI18n } from 'vue-i18n'

const emit = defineEmits(['toggle'])
const { t } = useI18n()
const router = useRouter()
const authStore = useAuthStore()

const email = ref('')
const password = ref('')
const keepSession = ref(false)
const isLoading = ref(false)
const errorMessage = ref('')
const showPassword = ref(false)

const handleLogin = async () => {
  if (!email.value || !password.value) return
  
  isLoading.value = true
  errorMessage.value = ''

  try {
    await authStore.login(email.value.trim().toLowerCase(), password.value, keepSession.value)
    
    // Al iniciar sesión, el store ya tiene el rol. Redirigir según corresponda.
    const role = (authStore.role || 'PASSENGER').toUpperCase()
    if (role === 'ADMIN') router.push('/admin')
    else if (role === 'DRIVER') router.push('/driver')
    else if (role === 'PROMOTER') router.push('/promoter')
    else router.push('/map')

  } catch (error: any) {
    console.error('SIBU | Error Login:', error)
    if (error.message?.includes('Invalid login credentials')) {
      errorMessage.value = t('auth.invalidCreds')
    } else {
      errorMessage.value = error.message || t('common.error')
    }
  } finally {
    isLoading.value = false
  }
}
</script>

<template>
  <div class="login-form">
    <form @submit.prevent="handleLogin" class="form-container">
      <!-- Email -->
      <div class="field">
        <label class="field-label">{{ t('auth.emailLabel') }}</label>
        <div class="input-wrap">
          <span class="material-icons input-icon">alternate_email</span>
          <input
            v-model="email"
            type="email"
            :placeholder="t('auth.emailPlaceholder')"
            required
            class="field-input"
          />
        </div>
      </div>

      <!-- Password -->
      <div class="field">
        <label class="field-label">{{ t('auth.passLabel') }}</label>
        <div class="input-wrap">
          <span class="material-icons input-icon">lock</span>
          <input
            v-model="password"
            :type="showPassword ? 'text' : 'password'"
            placeholder="••••••••"
            required
            class="field-input"
          />
          <button
            type="button"
            class="toggle-pw"
            @click="showPassword = !showPassword"
          >
            <span class="material-icons">{{ showPassword ? 'visibility_off' : 'visibility' }}</span>
          </button>
        </div>
      </div>

      <!-- Keep Session -->
      <div class="options-row">
        <label class="checkbox-container">
          <input type="checkbox" v-model="keepSession" />
          <span class="checkmark"></span>
          <span class="checkbox-label">{{ t('auth.keepSession') }}</span>
        </label>
      </div>

      <!-- Error Message -->
      <transition name="shake">
        <div v-if="errorMessage" class="error-box">
          <span class="material-icons">error_outline</span>
          {{ errorMessage }}
        </div>
      </transition>

      <!-- Submit Button -->
      <button type="submit" class="submit-btn" :disabled="isLoading">
        <span v-if="isLoading" class="loader"></span>
        <span v-else>{{ t('auth.loginTab') }}</span>
      </button>

      <!-- Switch -->
      <p class="switch-p">
        {{ t('auth.noAccount') }}
        <button type="button" @click="emit('toggle')" class="switch-btn">
          {{ t('auth.registerHere') }}
        </button>
      </p>
    </form>
  </div>
</template>

<style scoped>
.login-form {
  padding: 1.5rem 2rem 2rem;
}

.form-container {
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}

.field {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.field-label {
  font-size: 0.75rem;
  font-weight: 700;
  color: var(--text-secondary);
  padding-left: 0.5rem;
}

.input-wrap {
  position: relative;
  display: flex;
  align-items: center;
}

.input-icon {
  position: absolute;
  left: 1rem;
  font-size: 1.1rem;
  color: var(--text-secondary);
  opacity: 0.7;
}

.field-input {
  width: 100%;
  padding: 0.875rem 1rem 0.875rem 2.75rem;
  background: var(--bg-primary);
  border: 1.5px solid var(--border-color);
  border-radius: 1rem;
  color: var(--text-primary);
  font-family: inherit;
  font-size: 0.95rem;
  transition: all 0.2s;
}

.field-input:focus {
  outline: none;
  border-color: var(--active-color);
  box-shadow: 0 0 0 4px rgba(254, 231, 21, 0.1);
}

.toggle-pw {
  position: absolute;
  right: 1rem;
  background: none;
  border: none;
  color: var(--text-secondary);
  cursor: pointer;
  display: flex;
}

/* Checkbox Estilizado */
.checkbox-container {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  cursor: pointer;
}

.checkbox-container input {
  display: none;
}

.checkmark {
  width: 1.25rem;
  height: 1.25rem;
  border: 1.5px solid var(--border-color);
  border-radius: 6px;
  position: relative;
  transition: all 0.2s;
}

.checkbox-container input:checked + .checkmark {
  background: var(--active-color);
  border-color: var(--active-color);
}

.checkmark:after {
  content: "check";
  font-family: 'Material Icons';
  position: absolute;
  font-size: 0.9rem;
  color: #101820;
  display: none;
}

.checkbox-container input:checked + .checkmark:after {
  display: block;
}

.checkbox-label {
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--text-secondary);
}

/* Botones */
.submit-btn {
  width: 100%;
  padding: 1rem;
  background: var(--active-color);
  color: #101820;
  border: none;
  border-radius: 1rem;
  font-weight: 800;
  font-size: 1rem;
  cursor: pointer;
  margin-top: 0.5rem;
  transition: all 0.2s;
  display: flex;
  justify-content: center;
}

.submit-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.submit-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 5px 15px rgba(254, 231, 21, 0.3);
}

.error-box {
  background: rgba(239, 68, 68, 0.1);
  color: #ef4444;
  padding: 0.75rem 1rem;
  border-radius: 0.75rem;
  font-size: 0.85rem;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.switch-p {
  text-align: center;
  font-size: 0.85rem;
  color: var(--text-secondary);
  margin-top: 0.5rem;
}

.switch-btn {
  background: none;
  border: none;
  color: var(--active-color);
  font-weight: 800;
  cursor: pointer;
  padding: 0;
  margin-left: 0.25rem;
  text-decoration: underline;
}

.loader {
  width: 1.2rem;
  height: 1.2rem;
  border: 2px solid rgba(16, 24, 32, 0.3);
  border-top-color: #101820;
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin { to { transform: rotate(360deg); } }

.shake-enter-active {
  animation: shake 0.4s cubic-bezier(.36,.07,.19,.97) both;
}

@keyframes shake {
  10%, 90% { transform: translate3d(-1px, 0, 0); }
  20%, 80% { transform: translate3d(2px, 0, 0); }
  30%, 50%, 70% { transform: translate3d(-4px, 0, 0); }
  40%, 60% { transform: translate3d(4px, 0, 0); }
}
</style>
