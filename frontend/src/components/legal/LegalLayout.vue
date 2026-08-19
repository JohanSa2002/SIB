<template>
  <div class="legal-page">
    <header class="legal-nav">
      <router-link to="/" class="legal-nav__brand">
        <img src="/titulosib.png" alt="SIB Panamá" class="legal-nav__logo" />
      </router-link>
      <router-link to="/" class="legal-nav__back">← Volver al inicio</router-link>
    </header>

    <main class="legal-main">
      <h1 class="legal-title">{{ title }}</h1>
      <p v-if="updated" class="legal-updated">Última actualización: {{ updated }}</p>
      <div class="legal-content">
        <slot />
      </div>
    </main>

    <footer class="legal-footer">
      <nav class="legal-footer__links" aria-label="Enlaces legales">
        <router-link to="/privacy-policy">Privacidad</router-link>
        <router-link to="/terms">Términos</router-link>
        <router-link to="/contact">Contacto</router-link>
      </nav>
      <p class="legal-footer__copy">© 2026 SIB Panamá.</p>
    </footer>
  </div>
</template>

<script setup lang="ts">
defineProps<{
  title: string
  updated?: string
}>()
</script>

<style scoped>
.legal-page {
  min-height: 100vh;
  background-color: #050505;
  color: #ffffff;
  font-family: 'Inter', system-ui, -apple-system, sans-serif;
}

.legal-nav {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 24px 4%;
  border-bottom: 1px solid rgba(255, 255, 255, 0.08);
}
.legal-nav__brand { display: flex; align-items: center; }
.legal-nav__logo { height: 32px; width: auto; }
.legal-nav__back {
  color: #a1a1aa;
  text-decoration: none;
  font-size: 0.9rem;
  font-weight: 500;
}
@media (hover: hover) and (pointer: fine) {
  .legal-nav__back:hover { color: #ffffff; }
}

.legal-main {
  max-width: 760px;
  margin: 0 auto;
  padding: 64px 5% 96px;
}

.legal-title {
  font-size: clamp(2rem, 5vw, 2.75rem);
  font-weight: 800;
  letter-spacing: -0.02em;
  margin-bottom: 8px;
}

.legal-updated {
  color: #a1a1aa;
  font-size: 0.9rem;
  margin-bottom: 40px;
}

.legal-content :deep(h2) {
  font-size: 1.3rem;
  font-weight: 700;
  margin-top: 40px;
  margin-bottom: 12px;
  color: #ffffff;
}
.legal-content :deep(h2:first-child) { margin-top: 0; }

.legal-content :deep(p) {
  color: #c0c0c8;
  line-height: 1.7;
  margin-bottom: 16px;
}

.legal-content :deep(ul) {
  color: #c0c0c8;
  line-height: 1.7;
  margin: 0 0 16px;
  padding-left: 20px;
}
.legal-content :deep(li) { margin-bottom: 8px; }

.legal-content :deep(a) {
  color: #fee715;
  text-decoration: underline;
  text-underline-offset: 2px;
}

.legal-content :deep(strong) { color: #ffffff; }

.legal-footer {
  border-top: 1px solid rgba(255, 255, 255, 0.08);
  padding: 32px 4%;
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 16px;
}
.legal-footer__links { display: flex; gap: 24px; }
.legal-footer__links a {
  color: #a1a1aa;
  text-decoration: none;
  font-size: 0.9rem;
}
@media (hover: hover) and (pointer: fine) {
  .legal-footer__links a:hover { color: #ffffff; }
}
.legal-footer__copy { color: #71717a; font-size: 0.85rem; margin: 0; }
</style>
