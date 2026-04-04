<script setup lang="ts">
import { useRouter } from 'vue-router'

const props = defineProps<{
  title: string
  subtitle?: string
  backTo?: string
}>()

const router = useRouter()

function goBack() {
  router.push(props.backTo ?? '/admin')
}
</script>

<template>
  <header class="page-header">
    <button class="back-btn" @click="goBack" aria-label="Volver al panel">
      <span class="material-icons notranslate" translate="no" aria-hidden="true">arrow_back</span>
      <span class="back-label">Panel</span>
    </button>

    <div class="header-content">
      <h1 class="header-title">{{ title }}</h1>
      <p v-if="subtitle" class="header-sub">{{ subtitle }}</p>
    </div>

    <div class="header-actions">
      <slot />
    </div>
  </header>
</template>

<style scoped>
.page-header {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 1rem 1rem 1.25rem;
  border-bottom: 1px solid var(--border-color);
  margin-bottom: 1.5rem;
  flex-wrap: wrap;
}

.back-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.375rem;
  padding: 0.5rem 0.875rem 0.5rem 0.625rem;
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 99px;
  color: var(--text-secondary);
  font-size: 0.8125rem;
  font-weight: 700;
  cursor: pointer;
  transition: border-color 0.15s ease, color 0.15s ease;
  flex-shrink: 0;
  min-height: 36px;
}

.back-btn:focus-visible {
  outline: 2px solid var(--active-color);
  outline-offset: 2px;
}

@media (hover: hover) {
  .back-btn:hover {
    border-color: var(--active-color);
    color: var(--text-primary);
  }
}

.back-btn .material-icons {
  font-size: 1rem;
}

.header-content {
  flex: 1;
  min-width: 0;
}

.header-title {
  font-size: clamp(1.25rem, 4vw, 1.75rem);
  font-weight: 900;
  color: var(--text-primary);
  letter-spacing: -0.03em;
  margin: 0;
  line-height: 1.2;
}

.header-sub {
  font-size: 0.8125rem;
  color: var(--text-secondary);
  font-weight: 500;
  margin: 0.125rem 0 0;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-shrink: 0;
}

@media (prefers-reduced-motion: reduce) {
  .back-btn {
    transition: none;
  }
}
</style>
