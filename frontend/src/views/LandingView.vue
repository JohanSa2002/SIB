<template>
  <div class="page dark-theme">

    <!-- PREMIUM NAV -->
    <nav class="nav" :class="{ 'nav--solid': scrolled, 'nav--hidden': !navVisible }">
      <div class="nav__wrap">
        <div class="nav__brand" @click="scrollToTop">
          <img src="/titulosib.png" alt="SIB Panamá" class="nav__logo" />
        </div>
        <div class="nav__actions">
          <button class="lang-btn" @click="confirmToggleLanguage" :title="t('menu.translate')" :aria-label="t('menu.translate')">
            <span class="material-icons notranslate" translate="no" aria-hidden="true">translate</span>
          </button>
          <button class="nav__link hidden-mobile" @click="scrollToInstall">
            {{ t('landing.nav.howToInstall') }}
          </button>
          <button class="btn-glow" @click="launchApp('nav')">
            <span>{{ t('landing.nav.openApp') }}</span>
            <span class="material-icons notranslate" translate="no" aria-hidden="true">arrow_forward</span>
          </button>
        </div>
      </div>
    </nav>

    <!-- PREMIUM HERO -->
    <header class="hero">
      <div class="hero__background">
        <div class="hero__glow hero__glow--1"></div>
        <div class="hero__glow hero__glow--2"></div>
      </div>
      <img src="/landing-bg-bus.webp" fetchpriority="high" :alt="t('landing.hero.imgAlt')" class="hero__img" />
      <div class="hero__overlay"></div>

      <div class="hero__content">


            <h1 class="hero__title fade-in-up" style="animation-delay: 0.2s;">
              {{ t('landing.hero.titleLine1') }} <br />
              <span class="text-gradient">{{ t('landing.hero.titleLine2') }}</span>
            </h1>

            <p class="hero__desc fade-in-up" style="animation-delay: 0.3s;">
              {{ t('landing.hero.desc') }}
            </p>

            <div class="hero__trust fade-in-up" style="animation-delay: 0.35s;">
              <div class="trust-pill">
                <span class="material-icons notranslate" translate="no" aria-hidden="true">star</span>
                <span class="material-icons notranslate" translate="no" aria-hidden="true">star</span>
                <span class="material-icons notranslate" translate="no" aria-hidden="true">star</span>
                <span class="material-icons notranslate" translate="no" aria-hidden="true">star</span>
                <span class="material-icons notranslate" translate="no" aria-hidden="true">star</span>
                <span class="trust-text">{{ t('landing.hero.trust') }}</span>
              </div>
            </div>

            <div class="hero__btns fade-in-up" style="animation-delay: 0.4s;">
              <button class="btn-primary" @click="launchApp('hero')">
                <span class="material-icons notranslate" translate="no" aria-hidden="true">directions_bus</span>
                {{ t('landing.hero.trackNow') }}
              </button>
              <button class="btn-secondary" @click="scrollToInstall">
                <span class="material-icons notranslate" translate="no" aria-hidden="true">add_box</span>
                {{ t('landing.hero.addToHome') }}
              </button>
            </div>
      </div>
    </header>

    <!-- PREMIUM FEATURES -->
    <section class="features">
      <div class="features__wrap">
        
        <div class="feature-card reveal">
          <div class="feature-card__icon-wrap cyan-glow">
            <span class="material-icons feature-card__icon notranslate" translate="no" aria-hidden="true">my_location</span>
          </div>
          <h3 class="feature-card__title">{{ t('landing.features.trackTitle') }}</h3>
          <p class="feature-card__desc">{{ t('landing.features.trackDesc') }}</p>
        </div>

        <div class="feature-card reveal" style="transition-delay: 0.1s;">
          <div class="feature-card__icon-wrap yellow-glow">
            <span class="material-icons feature-card__icon notranslate" translate="no" aria-hidden="true">local_offer</span>
          </div>
          <h3 class="feature-card__title">{{ t('landing.features.offersTitle') }}</h3>
          <p class="feature-card__desc">{{ t('landing.features.offersDesc') }}</p>
        </div>

        <div class="feature-card reveal" style="transition-delay: 0.2s;">
          <div class="feature-card__icon-wrap pink-glow">
            <span class="material-icons feature-card__icon notranslate" translate="no" aria-hidden="true">bolt</span>
          </div>
          <h3 class="feature-card__title">{{ t('landing.features.instantTitle') }}</h3>
          <p class="feature-card__desc">{{ t('landing.features.instantDesc') }}</p>
        </div>

      </div>
    </section>

    <!-- PREMIUM INSTALL GUIDE -->
    <section id="install-guide" class="install">
      <div class="install__orb install__orb--1"></div>
      <div class="install__orb install__orb--2"></div>
      <div class="install__wrap">
        
        <div class="install__header reveal">
          <p class="install__eyebrow">{{ t('landing.install.eyebrow') }}</p>
          <h2 class="install__title">{{ t('landing.install.title') }}</h2>
          <p class="install__sub">{{ t('landing.install.sub') }}</p>
        </div>

        <div class="install__grid">
          
          <!-- iPhone Card -->
          <div class="icard reveal">
            <div class="icard__header">
              <div class="icard__icon icard__icon--apple">
                <svg viewBox="0 0 170 170" fill="currentColor" width="26" height="26" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                  <path d="M150.37 130.25c-2.45 5.66-5.35 10.87-8.71 15.66-4.58 6.53-8.33 11.05-11.22 13.56-4.48 4.12-9.28 6.23-14.42 6.35-3.69 0-8.14-1.05-13.32-3.18-5.197-2.12-9.973-3.17-14.34-3.17-4.58 0-9.492 1.05-14.746 3.17-5.262 2.13-9.501 3.24-12.742 3.35-4.929.21-9.842-1.96-14.746-6.52-3.13-2.73-7.045-7.41-11.735-14.04-5.032-7.08-9.169-15.29-12.41-24.65-3.471-10.11-5.211-19.9-5.211-29.378 0-10.857 2.346-20.221 7.045-28.068 3.693-6.303 8.606-11.275 14.755-14.925s12.793-5.51 19.948-5.629c3.915 0 9.049 1.211 15.429 3.591 6.362 2.388 10.447 3.599 12.238 3.599 1.339 0 5.877-1.416 13.57-4.239 7.275-2.618 13.415-3.702 18.445-3.275 13.63 1.1 23.87 6.473 30.68 16.153-12.19 7.386-18.22 17.731-18.1 31.002.11 10.337 3.86 18.939 11.23 25.769 3.34 3.17 7.07 5.62 11.22 7.36-.9 2.61-1.85 5.11-2.86 7.51zM119.11 7.24c0 8.102-2.96 15.667-8.86 22.669-7.12 8.324-15.732 13.134-25.071 12.375a25.222 25.222 0 0 1-.188-3.07c0-7.778 3.386-16.102 9.399-22.908 3.002-3.446 6.82-6.311 11.45-8.597 4.62-2.252 8.99-3.497 13.1-3.71.12 1.017.17 2.033.17 3.041z"/>
                </svg>
              </div>
              <div>
                <h3 class="icard__device">{{ t('landing.install.iosDevice') }}</h3>
                <span class="icard__browser">{{ t('landing.install.iosBrowser') }}</span>
              </div>
            </div>
            <ol class="icard__steps">
              <li>
                <div class="icard__step-num">1</div>
                <div v-html="t('landing.install.iosStep1')"></div>
              </li>
              <li>
                <div class="icard__step-num">2</div>
                <div><span v-html="t('landing.install.iosStep2')"></span> <span class="material-icons step-inline-icon notranslate" translate="no" aria-hidden="true">ios_share</span></div>
              </li>
              <li>
                <div class="icard__step-num">3</div>
                <div><span v-html="t('landing.install.iosStep3')"></span> <span class="material-icons step-inline-icon notranslate" translate="no" aria-hidden="true">add_box</span></div>
              </li>
            </ol>
          </div>

          <!-- Android Card -->
          <div class="icard reveal" style="transition-delay: 0.15s;">
            <div class="icard__header">
              <div class="icard__icon icard__icon--android">
                <span class="material-icons notranslate" translate="no" aria-hidden="true">android</span>
              </div>
              <div>
                <h3 class="icard__device">{{ t('landing.install.androidDevice') }}</h3>
                <span class="icard__browser">{{ t('landing.install.androidBrowser') }}</span>
              </div>
            </div>
            <ol class="icard__steps">
              <li>
                <div class="icard__step-num">1</div>
                <div v-html="t('landing.install.androidStep1')"></div>
              </li>
              <li>
                <div class="icard__step-num">2</div>
                <div v-html="t('landing.install.androidStep2')"></div>
              </li>
              <li>
                <div class="icard__step-num">3</div>
                <div v-html="t('landing.install.androidStep3')"></div>
              </li>
            </ol>
          </div>

        </div>

        <div class="install__footer reveal">
          <button class="btn-primary btn-primary--large" @click="launchApp('install_footer')">
            <span class="material-icons notranslate" translate="no" aria-hidden="true">directions_bus</span>
            {{ t('landing.install.continueButton') }}
          </button>
        </div>

      </div>
    </section>

    <!-- FOOTER -->
    <footer class="footer">
      <div class="footer__wrap">
        <img src="/titulosib.png" alt="SIB Panamá" class="footer__logo" />
        <nav class="footer__links" aria-label="Enlaces legales">
          <router-link to="/privacy-policy">{{ t('landing.footer.privacy') }}</router-link>
          <router-link to="/terms">{{ t('landing.footer.terms') }}</router-link>
          <router-link to="/contact">{{ t('landing.footer.contact') }}</router-link>
        </nav>
        <p class="footer__copy">{{ t('landing.footer.copy') }}</p>
      </div>
    </footer>

  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { analyticsService } from '@/services/analyticsService'

const router = useRouter()
const { t, locale } = useI18n()
const scrolled = ref(false)
const navVisible = ref(true)
let lastScrollY = 0

const toggleLanguage = () => {
  locale.value = locale.value === 'es' ? 'en' : 'es'
  localStorage.setItem('user_lang', locale.value)
}
const otherLangName = computed(() => t(locale.value === 'es' ? 'menu.langEn' : 'menu.langEs'))
const confirmToggleLanguage = () => {
  if (confirm(t('menu.translateConfirm', { lang: otherLangName.value }))) {
    toggleLanguage()
  }
}

// Lógica mejorada del scroll con Hysteresis para evitar el "flickering" o jittering (Bug Fix de la Navbar)
const onScroll = () => {
  const currentScrollY = window.scrollY
  
  // Cambiar a diseño sólido muy rápido
  scrolled.value = currentScrollY > 10
  
  // En el tope, siempre visible
  if (currentScrollY < 80) {
    navVisible.value = true
  } 
  // Scroll hacia abajo (Ocultar) - Threshold de 15px para evitar ocultar por saltitos
  else if (currentScrollY > lastScrollY + 15) {
    navVisible.value = false
  } 
  // Scroll hacia arriba (Mostrar) - Threshold rápido
  else if (currentScrollY < lastScrollY - 10) {
    navVisible.value = true
  }
  
  // Actualizar la última posición solo si se movió lo suficiente
  if (Math.abs(currentScrollY - lastScrollY) > 10) {
      lastScrollY = currentScrollY
  }
}

// Los efectos de revelado (.reveal → .active) los maneja el IntersectionObserver
// de abajo — es más barato que recalcular getBoundingClientRect() en cada scroll.
let observer: IntersectionObserver | null = null

// Embudo de analítica (ticket F4): profundidad de scroll, se dispara una sola vez.
let scroll75Logged = false
const onScrollDepth = () => {
  if (scroll75Logged) return
  const scrollable = document.documentElement.scrollHeight - window.innerHeight
  if (scrollable <= 0) return
  const pct = (window.scrollY / scrollable) * 100
  if (pct >= 75) {
    scroll75Logged = true
    try {
      analyticsService.logEvent({ event_name: 'scroll_75' })
    } catch (e) { /* noop */ }
  }
}

// Captura beforeinstallprompt solo para medir el embudo de instalación (F4).
// El botón de instalación de un toque (C3) se implementa en un sprint aparte;
// aquí únicamente registramos si el navegador ofreció instalar y qué eligió el usuario.
let deferredInstallPrompt: any = null
const onBeforeInstallPrompt = (e: Event) => {
  deferredInstallPrompt = e
  try {
    analyticsService.logEvent({ event_name: 'install_prompt_shown' })
  } catch (err) { /* noop */ }
}
const onAppInstalled = () => {
  try {
    analyticsService.logEvent({ event_name: 'install_accepted' })
  } catch (e) { /* noop */ }
  deferredInstallPrompt = null
}

onMounted(() => {
  const savedLang = localStorage.getItem('user_lang')
  if (savedLang) {
    locale.value = savedLang
  }

  try {
    analyticsService.logEvent({ event_name: 'landing_view' })
  } catch (e) { /* noop */ }

  window.addEventListener('scroll', onScroll, { passive: true })
  window.addEventListener('scroll', onScrollDepth, { passive: true })
  window.addEventListener('beforeinstallprompt', onBeforeInstallPrompt)
  window.addEventListener('appinstalled', onAppInstalled)

  // IntersectionObserver ES más fiable que scroll manual para las animaciones
  observer = new IntersectionObserver(
    (entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('active')
          observer?.unobserve(entry.target) // Para de monitorear una vez activo
        }
      })
    },
    { threshold: 0.1 } // Activa cuando el 10% del elemento es visible
  )

  // Registrar todos los elementos con la clase .reveal
  document.querySelectorAll('.reveal').forEach(el => observer?.observe(el))

  // Redirigir si ya está instalada / Standalone
  const isStandalone =
    window.matchMedia('(display-mode: standalone)').matches ||
    (window.navigator as any).standalone === true

  if (isStandalone) {
    router.replace('/splash')
  }
})

onUnmounted(() => {
  window.removeEventListener('scroll', onScroll)
  window.removeEventListener('scroll', onScrollDepth)
  window.removeEventListener('beforeinstallprompt', onBeforeInstallPrompt)
  window.removeEventListener('appinstalled', onAppInstalled)
  observer?.disconnect()
})

// source distingue el punto de entrada para el embudo de analítica (F4):
// 'hero' es la conversión primaria; 'nav'/'install_footer' son reingresos secundarios.
const launchApp = (source: 'hero' | 'nav' | 'install_footer' = 'hero') => {
  try {
    analyticsService.logEvent({
      event_name: source === 'hero' ? 'cta_primary_click' : 'continue_to_app',
      properties: { cta: source },
    })
  } catch (e) { /* noop */ }
  router.push('/splash')
}

const scrollToInstall = () => {
  try {
    analyticsService.logEvent({ event_name: 'secondary_cta_click', properties: { cta: 'añadir_a_inicio' } })
  } catch (e) { /* noop */ }
  document.getElementById('install-guide')?.scrollIntoView({ behavior: 'smooth' })
}
const scrollToTop = () => window.scrollTo({ top: 0, behavior: 'smooth' })
</script>

<style scoped>
/* ─── BASE & THEME ─────────────────────────────────────────── */
.dark-theme {
  --bg-color: #050505;
  --bg-elevated: #121212;
  --text-main: #FFFFFF;
  --text-muted: #A1A1AA;
  --primary-color: #FEE715;
  --primary-glow: rgba(254, 231, 21, 0.4);
  --border-subtle: rgba(255, 255, 255, 0.08);
  --glass-bg: rgba(18, 18, 18, 0.6);
  --glass-border: rgba(255, 255, 255, 0.1);
}

.page {
  font-family: 'Inter', system-ui, -apple-system, sans-serif;
  background-color: var(--bg-color);
  color: var(--text-main);
  min-height: 100vh;
  overflow-x: hidden;
  -webkit-font-smoothing: antialiased;
}

/* ─── ANIMACIONES GLOBALES ────────────────────────────────── */
@keyframes fadeInUp {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}

.fade-in-up {
  opacity: 0;
  animation: fadeInUp 0.8s cubic-bezier(0.16, 1, 0.3, 1) forwards;
}

.reveal {
  opacity: 0;
  transform: translateY(20px);
  /* Marketing: puede ser más lento, pero solo transform + opacity */
  transition: opacity 700ms var(--ease-out), transform 700ms var(--ease-out);
}
.reveal.active {
  opacity: 1;
  transform: translateY(0);
}

/* ─── PREMIUM NAV ──────────────────────────────────────────── */
.nav {
  position: fixed; 
  top: 0; left: 0; right: 0; 
  z-index: 1000;
  height: 90px; 
  display: flex; align-items: center; 
  padding: 0 4%;
  transition:
    transform 300ms var(--ease-out),
    opacity 300ms var(--ease-out),
    height 300ms var(--ease-out),
    background-color 300ms ease,
    box-shadow 300ms ease;
  background: transparent;
}
.nav--hidden {
  transform: translateY(-100%);
  opacity: 0;
}
.nav--solid {
  height: 70px;
  background: rgba(5, 5, 5, 0.85);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border-bottom: 1px solid var(--border-subtle);
  box-shadow: 0 4px 30px rgba(0, 0, 0, 0.5);
}

.nav__wrap {
  max-width: 1200px; margin: 0 auto; width: 100%;
  display: flex; justify-content: space-between; align-items: center;
}
.nav__brand { cursor: pointer; display: flex; align-items: center; }
.nav__logo {
  height: 40px; /* Tamaño consistente, arregla el bug del salto */
  width: auto;
  transition: transform 0.3s ease;
}
.nav--solid .nav__logo {
  height: 36px;
}
@media (hover: hover) and (pointer: fine) {
  .nav__brand:hover .nav__logo { transform: scale(1.05); }
}

.nav__actions { display: flex; align-items: center; gap: 24px; }

.lang-btn {
  width: 40px; height: 40px;
  border-radius: 12px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid var(--glass-border);
  color: var(--text-main);
  cursor: pointer;
  display: flex; align-items: center; justify-content: center;
  transition: background-color 200ms ease, color 200ms ease, border-color 200ms ease, transform var(--dur-press) var(--ease-out);
  backdrop-filter: blur(10px);
}
.lang-btn .material-icons { font-size: 20px; }
@media (hover: hover) and (pointer: fine) {
  .lang-btn:hover {
    background: var(--primary-color);
    color: #000;
    border-color: var(--primary-color);
  }
}

.nav__link {
  background: none; border: none; color: var(--text-muted);
  font-family: inherit; font-size: 0.95rem; font-weight: 500;
  cursor: pointer; transition: color 0.2s ease;
}
@media (hover: hover) and (pointer: fine) {
  .nav__link:hover { color: var(--text-main); }
}

/* Botón Nav Brillante */
.btn-glow {
  display: flex; align-items: center; gap: 8px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid var(--glass-border);
  color: var(--text-main);
  padding: 10px 20px; border-radius: 999px;
  font-weight: 600; font-size: 0.9rem;
  cursor: pointer;
  transition: background-color 200ms ease, color 200ms ease, border-color 200ms ease, box-shadow 200ms ease, transform 200ms var(--ease-out);
  backdrop-filter: blur(10px);
}
.btn-glow .material-icons { font-size: 18px; transition: transform 200ms var(--ease-out); }
.btn-glow:active, .lang-btn:active { transform: scale(0.97); }
@media (hover: hover) and (pointer: fine) {
  .btn-glow:hover {
    background: var(--primary-color);
    color: #000;
    box-shadow: 0 0 20px var(--primary-glow);
    transform: translateY(-2px);
    border-color: var(--primary-color);
  }
  .btn-glow:hover .material-icons { transform: translateX(4px); }
}

/* ─── HERO SECCTION ─────────────────────────────────────────── */
.hero {
  position: relative; 
  min-height: 100vh;
  display: flex; align-items: center;
  padding: 100px 4% 60px;
  overflow: hidden;
}

.hero__background {
  position: absolute; inset: 0; z-index: 0;
  background: var(--bg-color);
}
.hero__glow {
  position: absolute; border-radius: 50%; filter: blur(100px); opacity: 0.4;
  animation: floatBlobs 10s ease-in-out infinite alternate;
}
.hero__glow--1 {
  top: -10%; left: -10%; width: 50vw; height: 50vw;
  background: rgba(43, 88, 118, 0.6); /* Azul oscuro lujoso */
}
.hero__glow--2 {
  bottom: 0; right: -10%; width: 40vw; height: 40vw;
  background: rgba(78, 67, 118, 0.5); /* Violeta profundo */
  animation-delay: -5s;
}
@keyframes floatBlobs {
  0% { transform: translate(0, 0) scale(1); }
  100% { transform: translate(5%, 10%) scale(1.1); }
}

.hero__img {
  position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover;
  opacity: 0.35; mix-blend-mode: luminosity;
  mask-image: linear-gradient(to bottom, black 50%, transparent 100%);
  -webkit-mask-image: linear-gradient(to bottom, rgba(0,0,0,1) 40%, rgba(0,0,0,0) 100%);
}
.hero__overlay {
  position: absolute; inset: 0;
  background: radial-gradient(circle at center, transparent 0%, var(--bg-color) 100%);
}

.hero__content {
  position: relative; z-index: 10;
  max-width: 800px;
  margin: 0 auto;
  text-align: center;
  display: flex; flex-direction: column; align-items: center;
}

/* (badge removed) */

.hero__title {
  font-size: clamp(3rem, 7vw, 5.5rem);
  font-weight: 800; line-height: 1.1; letter-spacing: -0.03em;
  margin-bottom: 24px;
}
.text-gradient {
  background: linear-gradient(to right, #ffffff, #a1a1aa);
  background-clip: text;
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}

.hero__desc {
  font-size: clamp(1rem, 2vw, 1.25rem);
  color: var(--text-muted); line-height: 1.6;
  max-width: 600px; margin: 0 auto 40px;
}

.hero__btns {
  display: flex; gap: 16px; flex-wrap: wrap; justify-content: center;
}

.hero__trust { margin-bottom: 16px; }
.trust-pill { display: inline-flex; align-items: center; gap: 8px; padding: 8px 12px; border-radius: 999px; background: rgba(255,255,255,0.03); border: 1px solid rgba(255,255,255,0.04); }
.trust-pill .material-icons { color: #fbbf24; font-size: 18px; }
.trust-text { color: var(--text-muted); font-weight: 600; margin-left: 6px; font-size: 0.95rem; }

/* Botones principales */
.btn-primary {
  display: flex; align-items: center; gap: 10px;
  background: var(--primary-color); color: #000;
  border: none; border-radius: 12px;
  padding: 16px 32px; font-size: 1.05rem; font-weight: 700;
  cursor: pointer;
  transition: transform 200ms var(--ease-out), box-shadow 200ms ease;
  box-shadow: 0 10px 30px rgba(254, 231, 21, 0.2);
}
@media (hover: hover) and (pointer: fine) {
  .btn-primary:hover {
    transform: translateY(-3px) scale(1.02);
    box-shadow: 0 15px 40px rgba(254, 231, 21, 0.4);
  }
}

.btn-secondary {
  display: flex; align-items: center; gap: 10px;
  background: rgba(255, 255, 255, 0.05); color: var(--text-main);
  border: 1px solid var(--border-subtle); border-radius: 12px;
  padding: 16px 32px; font-size: 1.05rem; font-weight: 600;
  cursor: pointer;
  transition: transform 200ms var(--ease-out), background-color 200ms ease, border-color 200ms ease;
  backdrop-filter: blur(10px);
}
@media (hover: hover) and (pointer: fine) {
  .btn-secondary:hover {
    background: rgba(255, 255, 255, 0.1);
    border-color: rgba(255, 255, 255, 0.2);
    transform: translateY(-3px);
  }
}

/* ─── FEATURES ─────────────────────────────────────────────── */
.features {
  padding: 100px 4%;
  position: relative; z-index: 2;
  background: var(--bg-color);
}
.features__wrap {
  max-width: 1200px; margin: 0 auto;
  display: grid; grid-template-columns: repeat(3, 1fr); gap: 32px;
}

.feature-card {
  background: var(--bg-elevated);
  border: 1px solid var(--border-subtle);
  border-radius: 24px; padding: 40px 32px;
  transition: transform 0.4s ease, border-color 0.4s ease;
  position: relative; overflow: hidden;
}
.feature-card::before {
  content: ''; position: absolute; inset: 0;
  background: radial-gradient(800px circle at var(--mouse-x, 50%) var(--mouse-y, -20%), rgba(255,255,255,0.03), transparent 40%);
  opacity: 0; transition: opacity 0.4s;
}
@media (hover: hover) and (pointer: fine) {
  .feature-card:hover {
    transform: translateY(-10px);
    border-color: rgba(255,255,255, 0.15);
  }
  .feature-card:hover::before { opacity: 1; }
}

.feature-card__icon-wrap {
  width: 64px; height: 64px; border-radius: 16px;
  display: flex; align-items: center; justify-content: center;
  margin-bottom: 24px;
}
.cyan-glow { background: rgba(6, 182, 212, 0.1); color: #06b6d4; box-shadow: 0 0 30px rgba(6, 182, 212, 0.2); }
.yellow-glow { background: rgba(250, 204, 21, 0.1); color: #facc15; box-shadow: 0 0 30px rgba(250, 204, 21, 0.2); }
.pink-glow { background: rgba(236, 72, 153, 0.1); color: #ec4899; box-shadow: 0 0 30px rgba(236, 72, 153, 0.2); }

.feature-card__icon { font-size: 32px; }
.feature-card__title { font-size: 1.3rem; font-weight: 700; margin-bottom: 12px; letter-spacing: -0.01em; }
.feature-card__desc  { font-size: 0.95rem; color: var(--text-muted); line-height: 1.6; }


/* ─── INSTALL ──────────────────────────────────────────────── */
.install {
  padding: 120px 4%;
  position: relative;
  overflow: hidden;
  background: #0c0c0c;
  border-top: 1px solid rgba(255,255,255,0.06);
}

/* Orbes de luz de fondo */
.install__orb {
  position: absolute; border-radius: 50%;
  pointer-events: none; filter: blur(80px);
}
.install__orb--1 {
  width: 500px; height: 500px;
  top: -100px; left: -150px;
  background: radial-gradient(circle, rgba(254,231,21,0.12) 0%, transparent 70%);
}
.install__orb--2 {
  width: 400px; height: 400px;
  bottom: -80px; right: -100px;
  background: radial-gradient(circle, rgba(6,182,212,0.1) 0%, transparent 70%);
}

.install__wrap { max-width: 900px; margin: 0 auto; position: relative; z-index: 2; }

.install__header { text-align: center; margin-bottom: 64px; }
.install__eyebrow {
  display: inline-block;
  color: var(--primary-color); font-size: 0.8rem; font-weight: 700;
  letter-spacing: 0.15em; text-transform: uppercase;
  margin-bottom: 16px;
  padding: 6px 16px; border-radius: 999px;
  background: rgba(254,231,21,0.08);
  border: 1px solid rgba(254,231,21,0.2);
}
.install__title {
  font-size: clamp(2rem, 5vw, 3.2rem); font-weight: 800;
  letter-spacing: -0.03em; margin-bottom: 16px;
  color: #fff;
}
.install__sub {
  font-size: 1.05rem; color: var(--text-muted);
  max-width: 500px; margin: 0 auto; line-height: 1.6;
}

.install__grid { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; margin-bottom: 56px; }

/* Tarjetas de instalación rediseñadas */
.icard {
  background: #181818;
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: 20px;
  padding: 36px 32px;
  transition: transform 0.3s ease, border-color 0.3s ease, box-shadow 0.3s ease;
}
@media (hover: hover) and (pointer: fine) {
  .icard:hover {
    transform: translateY(-6px);
    border-color: rgba(255,255,255,0.2);
    box-shadow: 0 20px 60px rgba(0,0,0,0.5);
  }
}

.icard__header {
  display: flex; align-items: center; gap: 16px;
  margin-bottom: 28px;
  padding-bottom: 24px;
  border-bottom: 1px solid rgba(255,255,255,0.07);
}
.icard__icon {
  width: 52px; height: 52px; border-radius: 14px;
  display: flex; align-items: center; justify-content: center;
  flex-shrink: 0;
}
.icard__icon .material-icons { font-size: 28px; }
.icard__icon--apple { background: rgba(255,255,255,0.08); color: #ffffff; }
.icard__icon--android { background: rgba(52,168,83,0.12); color: #4ade80; }

.icard__device { font-size: 1.1rem; font-weight: 700; color: #fff; margin-bottom: 2px; }
.icard__browser { font-size: 0.82rem; color: var(--text-muted); }

.icard__steps {
  list-style: none;
  display: flex; flex-direction: column; gap: 18px;
  counter-reset: none;
}
.icard__steps li {
  display: flex; gap: 14px; align-items: flex-start;
}
.icard__step-num {
  width: 26px; height: 26px; border-radius: 50%;
  background: rgba(254,231,21,0.1);
  border: 1px solid rgba(254,231,21,0.25);
  color: var(--primary-color);
  font-size: 0.78rem; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
  flex-shrink: 0; margin-top: 1px;
}
.icard__steps li > div:last-child {
  font-size: 0.92rem; color: #c0c0c8; line-height: 1.5;
}
.icard__steps li strong { color: #fff; font-weight: 600; }
.step-inline-icon {
  font-size: 16px; vertical-align: middle;
  margin: 0 2px; color: var(--text-muted);
}

.install__footer { text-align: center; }
.btn-primary--large {
  font-size: 1.05rem; padding: 18px 44px;
  border-radius: 14px; display: inline-flex;
  gap: 10px;
}

/* ─── FOOTER ───────────────────────────────────────────────── */
.footer {
  border-top: 1px solid var(--border-subtle);
  padding: 40px 4%; background: #000;
}
.footer__wrap {
  max-width: 1200px; margin: 0 auto;
  display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 20px;
}
.footer__logo { height: 28px; opacity: 0.5; filter: grayscale(1); transition: opacity 0.3s; }
@media (hover: hover) and (pointer: fine) {
  .footer__logo:hover { opacity: 1; filter: grayscale(0); }
}
.footer__links { display: flex; gap: 20px; }
.footer__links a { color: var(--text-muted); font-size: 0.9rem; text-decoration: none; }
@media (hover: hover) and (pointer: fine) {
  .footer__links a:hover { color: var(--text-main); }
}
.footer__copy { color: var(--text-muted); font-size: 0.9rem; }

/* ─── RESPONSIVE ───────────────────────────────────────────── */
@media (max-width: 900px) {
  .features__wrap { grid-template-columns: 1fr; }
  .install__grid { grid-template-columns: 1fr; }
}

@media (max-width: 768px) {
  .hidden-mobile { display: none; }
  .hero { align-items: center; padding-top: 140px; }
  .hero__title { font-size: 3rem; }
  .hero__btns { flex-direction: column; width: 100%; }
  .btn-primary, .btn-secondary { width: 100%; justify-content: center; }
  .footer__wrap { flex-direction: column; text-align: center; }
  .install { padding: 80px 4%; }
  .glass-card { padding: 32px 24px; }
}

/* Feedback de pulsación (gana a :hover al presionar) */
.btn-primary:active,
.btn-secondary:active {
  transform: scale(0.97);
  transition-duration: 100ms;
}

@media (prefers-reduced-motion: reduce) {
  .reveal {
    transform: none;
    transition: opacity 400ms ease;
  }
}
</style>