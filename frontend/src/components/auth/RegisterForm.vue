<script setup lang="ts">
import { ref, computed } from 'vue'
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
const isGoogleLoading = ref(false)
const errorMessage = ref('')
const showPassword = ref(false)
const isSuccess = ref(false)

const firstName = computed(() => fullName.value.trim().split(/\s+/)[0] || '')

const handleGoogleRegister = async () => {
  isGoogleLoading.value = true
  errorMessage.value = ''
  try {
    await authStore.loginWithGoogle()
  } catch (error: any) {
    console.error('SIBU | Error Google Register:', error)
    errorMessage.value = error.message || t('common.error')
    isGoogleLoading.value = false
  }
}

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
      const role = (authStore.role || 'PASSENGER').toUpperCase()
      if (role === 'ADMIN') router.push('/admin')
      else if (role === 'DRIVER') router.push('/driver')
      else if (role === 'PROMOTER') router.push('/promoter')
      else router.push('/home')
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
  <div class="register-form-content">
    <div v-if="isSuccess" class="success-wrap">
      <div class="glow-circle">
        <span class="material-icons notranslate" translate="no">check_circle</span>
      </div>
      <h2>{{ t('auth.welcomeTitle', { name: firstName }) }}</h2>
      <p>{{ t('auth.welcomeMessage') }}</p>
      <div class="dots-loader">
        <span></span><span></span><span></span>
      </div>
    </div>

    <form v-else @submit.prevent="handleRegister" class="premium-form">
      <div class="welcome-header">
        <h2>{{ t('auth.registerTab') }}</h2>
        <p>Únete a la nueva red de transporte</p>
      </div>

      <button type="button" class="google-btn" :disabled="isGoogleLoading" @click="handleGoogleRegister">
        <span v-if="isGoogleLoading" class="loader-google"></span>
        <template v-else>
          <svg class="google-icon" viewBox="0 0 48 48" aria-hidden="true">
            <path fill="#FFC107" d="M43.611,20.083H42V20H24v8h11.303c-1.649,4.657-6.08,8-11.303,8c-6.627,0-12-5.373-12-12c0-6.627,5.373-12,12-12c3.059,0,5.842,1.154,7.961,3.039l5.657-5.657C34.046,6.053,29.268,4,24,4C12.955,4,4,12.955,4,24c0,11.045,8.955,20,20,20c11.045,0,20-8.955,20-20C44,22.659,43.862,21.35,43.611,20.083z"/>
            <path fill="#FF3D00" d="M6.306,14.691l6.571,4.819C14.655,15.108,18.961,12,24,12c3.059,0,5.842,1.154,7.961,3.039l5.657-5.657C34.046,6.053,29.268,4,24,4C16.318,4,9.656,8.337,6.306,14.691z"/>
            <path fill="#4CAF50" d="M24,44c5.166,0,9.86-1.977,13.409-5.192l-6.19-5.238C29.211,35.091,26.715,36,24,36c-5.202,0-9.619-3.317-11.283-7.946l-6.522,5.025C9.505,39.556,16.227,44,24,44z"/>
            <path fill="#1976D2" d="M43.611,20.083H42V20H24v8h11.303c-0.792,2.237-2.231,4.166-4.087,5.571c0.001-0.001,0.002-0.001,0.003-0.002l6.19,5.238C36.971,39.205,44,34,44,24C44,22.659,43.862,21.35,43.611,20.083z"/>
          </svg>
          <span>{{ t('auth.googleRegister') }}</span>
        </template>
      </button>

      <div class="or-divider">
        <span>{{ t('auth.orEmail') }}</span>
      </div>

      <div class="input-group">
        <div class="field-container">
          <label>{{ t('auth.fullNameLabel') }}</label>
          <div class="input-inner">
            <span class="material-icons i-icon notranslate" translate="no">badge</span>
            <input
              v-model="fullName"
              type="text"
              :placeholder="t('auth.fullNamePlaceholder')"
              required
            />
          </div>
        </div>

        <div class="field-container">
          <label>{{ t('auth.emailLabel') }}</label>
          <div class="input-inner">
            <span class="material-icons i-icon notranslate" translate="no">mail_outline</span>
            <input
              v-model="email"
              type="email"
              placeholder="tu@correo.com"
              required
            />
          </div>
        </div>

        <div class="field-container">
          <label>{{ t('auth.passLabel') }}</label>
          <div class="input-inner">
            <span class="material-icons i-icon notranslate" translate="no">lock_outline</span>
            <input
              v-model="password"
              :type="showPassword ? 'text' : 'password'"
              :placeholder="t('auth.passMin8')"
              required
              minlength="8"
            />
            <button type="button" class="eye-btn" @click="showPassword = !showPassword">
              <span class="material-icons notranslate" translate="no">{{ showPassword ? 'visibility_off' : 'visibility' }}</span>
            </button>
          </div>
        </div>
      </div>

      <div class="form-options">
        <label class="custom-checkbox">
          <input type="checkbox" v-model="autoLocation" />
          <span class="checkmark"></span>
          <span class="cb-text">{{ t('auth.smartLocation') }}</span>
        </label>
      </div>

      <!-- Error UI -->
      <Transition name="shake">
        <div v-if="errorMessage" class="error-toast">
          <span class="material-icons notranslate" translate="no">warning_amber</span>
          <span>{{ errorMessage }}</span>
        </div>
      </Transition>

      <button type="submit" class="submit-action" :disabled="isLoading">
        <span v-if="isLoading" class="loader-white"></span>
        <span v-else>{{ t('auth.registerTab') }}</span>
        <span v-if="!isLoading" class="material-icons notranslate" translate="no">person_add_alt</span>
      </button>

      <div class="switch-footer">
        <span>{{ t('auth.hasAccount') }}</span>
        <button type="button" @click="emit('toggle')" class="text-link">
          {{ t('auth.loginHere') }}
        </button>
      </div>
    </form>
  </div>
</template>

<style scoped>
.register-form-content {
  padding: 1.5rem 2rem;
}

.success-wrap {
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  padding: 3rem 0;
  animation: zoomIn 0.5s ease-out;
}

.glow-circle {
  width: 90px;
  height: 90px;
  background: rgba(74, 222, 128, 0.1);
  color: #4ade80;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 1.5rem;
  box-shadow: 0 0 30px rgba(74, 222, 128, 0.2);
}

.glow-circle .material-icons {
  font-size: 4rem;
}

.success-wrap h2 {
  font-size: 1.75rem;
  margin-bottom: 0.5rem;
}

.success-wrap p {
  color: rgba(255,255,255,0.6);
  margin-bottom: 2rem;
}

.dots-loader {
  display: flex;
  gap: 0.5rem;
}

.dots-loader span {
  width: 8px;
  height: 8px;
  background: var(--active-color);
  border-radius: 50%;
  animation: dotBlink 1.4s infinite;
}

.dots-loader span:nth-child(2) { animation-delay: 0.2s; }
.dots-loader span:nth-child(3) { animation-delay: 0.4s; }

@keyframes dotBlink {
  0%, 80%, 100% { opacity: 0; }
  40% { opacity: 1; }
}

.premium-form {
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}

.welcome-header h2 {
  font-size: 1.5rem;
  font-weight: 800;
  margin: 0;
  color: #fff;
}

.welcome-header p {
  font-size: 0.9rem;
  color: rgba(255,255,255,0.5);
  margin: 0.25rem 0 0;
}

/* Google OAuth */
.google-btn {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
  padding: 0.9rem;
  background: #fff;
  color: #1f1f1f;
  border: 1px solid rgba(0, 0, 0, 0.1);
  border-radius: 1.25rem;
  font-size: 0.95rem;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.2s ease;
}

@media (hover: hover) and (pointer: fine) {
  .google-btn:hover:not(:disabled) {
    background: #f5f5f5;
    transform: scale(1.01);
  }
}

.google-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.google-icon {
  width: 1.25rem;
  height: 1.25rem;
  flex-shrink: 0;
}

.loader-google {
  width: 1.25rem;
  height: 1.25rem;
  border: 3px solid rgba(0, 0, 0, 0.1);
  border-top-color: #1f1f1f;
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

.or-divider {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  color: rgba(255, 255, 255, 0.4);
  font-size: 0.8rem;
  text-transform: uppercase;
  letter-spacing: 0.05em;
}

.or-divider::before,
.or-divider::after {
  content: '';
  flex: 1;
  height: 1px;
  background: rgba(255, 255, 255, 0.1);
}

.input-group {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.field-container {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}

.field-container label {
  font-size: 0.75rem;
  font-weight: 700;
  color: rgba(255,255,255,0.5);
  text-transform: uppercase;
  letter-spacing: 0.05em;
  padding-left: 0.25rem;
}

.input-inner {
  position: relative;
  display: flex;
  align-items: center;
}

.i-icon {
  position: absolute;
  left: 1rem;
  font-size: 1.25rem;
  color: rgba(255,255,255,0.4);
}

.input-inner input {
  width: 100%;
  background: rgba(255,255,255,0.05);
  border: 1.5px solid rgba(255,255,255,0.1);
  border-radius: 1rem;
  padding: 0.85rem 1rem 0.85rem 3rem;
  color: #fff;
  font-family: inherit;
  font-size: 1rem;
  transition: all 0.2s;
}

.input-inner input:focus {
  outline: none;
  background: rgba(255,255,255,0.08);
  border-color: var(--accent-text);
  box-shadow: 0 0 0 4px rgba(254, 231, 21, 0.1);
}

.eye-btn {
  position: absolute;
  right: 1rem;
  background: none;
  border: none;
  color: rgba(255,255,255,0.4);
  cursor: pointer;
  display: flex;
}

/* Checkbox */
.custom-checkbox {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  cursor: pointer;
}

.custom-checkbox input {
  display: none;
}

.checkmark {
  width: 1.25rem;
  height: 1.25rem;
  background: rgba(255,255,255,0.05);
  border: 1.5px solid rgba(255,255,255,0.1);
  border-radius: 6px;
  position: relative;
  transition: all 0.2s;
}

.custom-checkbox input:checked + .checkmark {
  background: var(--active-color);
  border-color: var(--accent-text);
}

.checkmark:after {
  content: "";
  position: absolute;
  left: 6px;
  top: 2px;
  width: 5px;
  height: 10px;
  border: solid #000;
  border-width: 0 2px 2px 0;
  transform: rotate(45deg);
  display: none;
}

.custom-checkbox input:checked + .checkmark:after {
  display: block;
}

.cb-text {
  font-size: 0.85rem;
  color: rgba(255,255,255,0.6);
  line-height: 1.3;
}

/* Submit Action */
.submit-action {
  width: 100%;
  padding: 1.1rem;
  background: var(--active-color);
  color: #101820;
  border: none;
  border-radius: 1.25rem;
  font-size: 1.1rem;
  font-weight: 800;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
  transition: all 0.3s ease;
}

@media (hover: hover) and (pointer: fine) {
  .submit-action:hover:not(:disabled) {
    transform: scale(1.02);
    box-shadow: 0 10px 20px rgba(254, 231, 21, 0.2);
  }
}

.submit-action:active:not(:disabled) {
  transform: scale(0.98);
}

.submit-action:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.error-toast {
  background: rgba(239, 68, 68, 0.15);
  color: #fb7185;
  padding: 0.875rem 1rem;
  border-radius: 1rem;
  font-size: 0.9rem;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 0.75rem;
  border: 1px solid rgba(239, 68, 68, 0.2);
}

.switch-footer {
  text-align: center;
  font-size: 0.9rem;
  color: rgba(255,255,255,0.5);
}

.text-link {
  background: none;
  border: none;
  color: var(--accent-text);
  font-weight: 800;
  padding: 0;
  margin-left: 0.5rem;
  cursor: pointer;
  text-decoration: underline;
}

.loader-white {
  width: 1.5rem;
  height: 1.5rem;
  border: 3px solid rgba(0,0,0,0.1);
  border-top-color: #000;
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

@keyframes zoomIn {
  from { opacity: 0; transform: scale(0.9); }
  to { opacity: 1; transform: scale(1); }
}
</style>
