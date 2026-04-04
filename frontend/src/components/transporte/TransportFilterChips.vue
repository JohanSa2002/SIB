<script setup lang="ts">
defineProps<{
  options: { value: string; label: string; icon?: string }[]
  modelValue: string
  label?: string
}>()

defineEmits<{ 'update:modelValue': [value: string] }>()
</script>

<template>
  <div class="filter-chips-group" :aria-label="label">
    <button
      v-for="opt in options"
      :key="opt.value"
      class="filter-chip"
      :class="{ 'filter-chip--active': modelValue === opt.value }"
      :aria-pressed="modelValue === opt.value"
      @click="$emit('update:modelValue', opt.value)"
    >
      <span v-if="opt.icon" class="material-icons notranslate chip-icon" translate="no" aria-hidden="true">{{ opt.icon }}</span>
      {{ opt.label }}
    </button>
  </div>
</template>

<style scoped>
.filter-chips-group {
  display: flex;
  gap: 0.5rem;
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  -webkit-overflow-scrolling: touch;
  scrollbar-width: none;
  padding-bottom: 2px; /* prevent clipping active border-bottom */
}

.filter-chips-group::-webkit-scrollbar {
  display: none;
}

.filter-chip {
  display: inline-flex;
  align-items: center;
  gap: 0.375rem;
  padding: 0.5rem 1rem;
  border-radius: 99px;
  border: 1.5px solid var(--border-color);
  background: var(--bg-primary);
  color: var(--text-secondary);
  font-size: 0.8125rem;
  font-weight: 700;
  white-space: nowrap;
  cursor: pointer;
  scroll-snap-align: start;
  transition: background 0.18s ease, border-color 0.18s ease, color 0.18s ease, transform 0.15s ease;
  min-height: 40px;
}

.filter-chip:active {
  transform: scale(0.95);
}

.filter-chip--active {
  background: var(--active-color);
  border-color: var(--active-color);
  color: #101820;
}

.chip-icon {
  font-size: 1rem;
}

@media (prefers-reduced-motion: reduce) {
  .filter-chip {
    transition: none;
  }
}
</style>
