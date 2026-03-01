<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { useI18n } from 'vue-i18n'

const emit = defineEmits(['toggle', 'success'])
const { t } = useI18n()
const router = useRouter()
const authStore = useAuthStore()

const fullName = ref('')
const email = ref('')
const password = ref('')
const autoLocation = ref(false)
const isLoading = ref(false)
const errorMessage = ref('')
const showPassword = ref(false)
const isSuccess = ref(false)

const handleRegister = async () => {
  if (!email.value || !password.value || !fullName.value) return
  
  isLoading.value = true
  errorMessage.value = ''

  try {
    await authStore.register(
      email.value.trim().toLowerCase(), 
      password.value, 
      fullName.value.trim(), 
      autoLocation.value
    )
    
    isSuccess.value = true
    setTimeout(() => {
      // Redirigir según el rol asignado (usualmente PASSENGER)
      const role = (authStore.role || 'PASSENGER').toUpperCase()
      if (role === 'ADMIN') router.push('/admin')
      else if (role === 'DRIVER') router.push('/driver')
      else if (role === 'PROMOTER') router.push('/promoter')
      else router.push('/map')
    }, 2000)

  } catch (error: any) {
    console.error('SIBU | Error Register:', error)
    if (error.message?.includes('already registered')) {
      errorMessage.value = t('auth.emailRegistered')
    } else {
      errorMessage.value = error.message || t('common.error')
    }
  } finally {
    isLoading.value = false
  }
}
</script>

<template>
  <div class="register-form">
    <!-- Éxito -->
    <div v-if="isSuccess" class="success-view">
      <div class="success-icon-wrap">
        <span class="material-icons">check_circle</span>
      </div>
      <h3>{{ t('auth.successTitle') }}</h3>
      <p>{{ t('common.loading') }}</p>
    </div>

    <!-- Formulario -->
    <form v-else @submit.prevent="handleRegister" class="form-container">
      <!-- Full Name -->
      <div class="field">
        <label class="field-label">{{ t('auth.fullNameLabel') }}</label>
        <div class="input-wrap">
          <span class="material-icons input-icon">person</span>
          <input
            v-model="fullName"
            type="text"
            :placeholder="t('auth.fullNamePlaceholder')"
            required
            class="field-input"
          />
        </div>
      </div>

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
            :placeholder="t('auth.passMin8')"
            required
            minlength="8"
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

      <!-- Smart Location -->
      <div class="options-row">
        <label class="checkbox-container">
          <input type="checkbox" v-model="autoLocation" />
          <span class="checkmark"></span>
          <span class="checkbox-label">{{ t('auth.smartLocation') }}</span>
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
        <span v-else>{{ t('auth.registerTab') }}</span>
      </button>

      <!-- Switch -->
      <p class="switch-p">
        {{ t('auth.hasAccount') }}
        <button type="button" @click="emit('toggle')" class="switch-btn">
          {{ t('auth.loginHere') }}
        </button>
      </p>
    </form>
  </div>
</template>

<style scoped>
.register-form {
  padding: 1.5rem 2rem 2rem;
}

.success-view {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 2rem 0;
  text-align: center;
  animation: zoomIn 0.4s ease-out;
}

@keyframes zoomIn {
  from { opacity: 0; transform: scale(0.9); }
  to { opacity: 1; transform: scale(1); }
}

.success-icon-wrap {
  width: 80px;
  height: 80px;
  background: rgba(74, 222, 128, 0.1);
  color: #4ade80;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.success-icon-wrap .material-icons {
  font-size: 3.5rem;
}

.form-container {
  display: flex;
  flex-direction: column;
  gap: 1.1rem;
}

.field {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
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
  padding: 0.8rem 1rem 0.8rem 2.75rem;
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
  font-size: 0.8rem;
  font-weight: 600;
  color: var(--text-secondary);
  line-height: 1.2;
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
