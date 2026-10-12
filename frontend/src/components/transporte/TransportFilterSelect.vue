<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'

const props = defineProps<{
  options: { value: string; label: string; icon?: string }[]
  modelValue: string
  placeholder?: string
}>()

const emit = defineEmits<{ 'update:modelValue': [value: string] }>()

const open = ref(false)
const root = ref<HTMLElement | null>(null)

const selected = computed(() => props.options.find(o => o.value === props.modelValue))
const isFiltered = computed(() => props.modelValue !== props.options[0]?.value)

function select(value: string) {
  emit('update:modelValue', value)
  open.value = false
}

function onOutsideClick(e: MouseEvent) {
  if (root.value && !root.value.contains(e.target as Node)) {
    open.value = false
  }
}

onMounted(() => document.addEventListener('mousedown', onOutsideClick))
onUnmounted(() => document.removeEventListener('mousedown', onOutsideClick))
</script>

<template>
  <div class="filter-select" ref="root">
    <button
      class="filter-trigger"
      :class="{ 'filter-trigger--active': isFiltered, 'filter-trigger--open': open }"
      :aria-expanded="open"
      aria-haspopup="listbox"
      @click="open = !open"
    >
      <span
        v-if="selected?.icon"
        class="material-icons notranslate trigger-icon"
        translate="no"
        aria-hidden="true"
      >{{ selected.icon }}</span>
      <span class="trigger-label">{{ selected?.label ?? placeholder }}</span>
      <span class="material-icons notranslate chevron" translate="no" aria-hidden="true">expand_more</span>
    </button>

    <Transition name="drop">
      <ul v-if="open" class="dropdown" role="listbox">
        <li
          v-for="opt in options"
          :key="opt.value"
          class="dropdown-item"
          :class="{ 'dropdown-item--selected': modelValue === opt.value }"
          role="option"
          :aria-selected="modelValue === opt.value"
          @mousedown.prevent="select(opt.value)"
        >
          <span
            v-if="opt.icon"
            class="material-icons notranslate item-icon"
            translate="no"
            aria-hidden="true"
          >{{ opt.icon }}</span>
          {{ opt.label }}
          <span
            v-if="modelValue === opt.value"
            class="material-icons notranslate check-icon"
            translate="no"
            aria-hidden="true"
          >check</span>
        </li>
      </ul>
    </Transition>
  </div>
</template>

<style scoped>
.filter-select {
  position: relative;
  flex-shrink: 0;
}

.filter-trigger {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  padding: 0 0.75rem;
  height: 38px;
  border-radius: 99px;
  border: 1.5px solid var(--border-color);
  background: var(--bg-secondary);
  color: var(--text-secondary);
  font-size: 0.8125rem;
  font-weight: 700;
  cursor: pointer;
  white-space: nowrap;
  transition: border-color 0.15s ease, background 0.15s ease, color 0.15s ease;
}

.filter-trigger--active {
  border-color: var(--accent-text);
  background: rgba(254, 231, 21, 0.1);
  color: var(--text-primary);
}

.filter-trigger--open {
  border-color: var(--accent-text);
}

.filter-trigger:focus-visible {
  outline: 2px solid var(--accent-text);
  outline-offset: 2px;
}

.trigger-icon {
  font-size: 0.9375rem;
  color: var(--accent-text);
}

.chevron {
  font-size: 1rem;
  transition: transform 0.2s ease;
}

.filter-trigger--open .chevron {
  transform: rotate(180deg);
}

/* Dropdown */
.dropdown {
  position: absolute;
  top: calc(100% + 6px);
  left: 0;
  min-width: 160px;
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 1rem;
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.18);
  list-style: none;
  margin: 0;
  padding: 0.375rem;
  z-index: 50;
  overflow: hidden;
}

.dropdown-item {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.625rem 0.75rem;
  border-radius: 0.625rem;
  font-size: 0.875rem;
  font-weight: 600;
  color: var(--text-secondary);
  cursor: pointer;
  transition: background 0.12s ease, color 0.12s ease;
}

@media (hover: hover) and (pointer: fine) {
  .dropdown-item:hover {
    background: var(--bg-secondary);
    color: var(--text-primary);
  }
}

.dropdown-item--selected {
  color: var(--text-primary);
  font-weight: 700;
}

.item-icon {
  font-size: 1rem;
  color: var(--accent-text);
  flex-shrink: 0;
}

.check-icon {
  font-size: 1rem;
  color: var(--accent-text);
  margin-left: auto;
}

/* Transition */
/* Se despliega desde su disparador (arriba), no desde el centro */
.drop-enter-active {
  transform-origin: top center;
  transition: opacity 180ms var(--ease-out), transform 180ms var(--ease-out);
}
.drop-leave-active {
  transform-origin: top center;
  transition: opacity 120ms var(--ease-out), transform 120ms var(--ease-out);
}
.drop-enter-from,
.drop-leave-to {
  opacity: 0;
  transform: translateY(-4px) scale(0.97);
}

@media (prefers-reduced-motion: reduce) {
  .filter-trigger,
  .chevron,
  .dropdown-item {
    transition: none;
  }
  .drop-enter-active,
  .drop-leave-active {
    transition: none;
  }
}
</style>
