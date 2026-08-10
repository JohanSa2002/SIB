<template>
  <Transition name="banner-slide">
    <div 
      v-if="isVisible" 
      class="best-stop-banner-compact"
      @click="$emit('click')"
    >
      <div class="banner-icon-bg">
        <span class="material-icons text-white text-[16px] notranslate" translate="no">directions_bus</span>
      </div>
      
      <div class="flex flex-col flex-1 truncate ml-2" style="min-width: 0;">
        <span class="text-[9px] uppercase font-bold text-gray-500 dark:text-gray-400 leading-none">
          {{ hasActiveBuses ? t('map.arrivalTime') : t('common.notice') }}
        </span>
        <span class="trigger-text-compact truncate leading-tight">
          {{ isLoading ? t('common.loading') : stopName }}
        </span>
      </div>
 
      <div v-if="hasActiveBuses || isLoading" class="eta-badge">
        <template v-if="isLoading">
          <div class="eta-loader"></div>
        </template>
        <template v-else-if="hasActiveBuses">
          <span class="eta-value">{{ typeof etaValue === 'number' ? formatDurationMinutes(etaValue) : etaValue }}</span>
          <span class="eta-unit">min</span>
        </template>
      </div>

      <button 
        @click.stop="$emit('close')" 
        class="ml-2 shrink-0 flex items-center gap-1 px-2.5 py-1 rounded-full bg-red-50 dark:bg-red-900/30 text-red-500 dark:text-red-400 text-[11px] font-bold hover:bg-red-100 dark:hover:bg-red-900/50 transition-colors"
      >
        <span class="material-icons notranslate" style="font-size:14px" translate="no">close</span>
        Cerrar ruta
      </button>
    </div>
  </Transition>
</template>

<script setup lang="ts">
import { useI18n } from 'vue-i18n'
import { formatDurationMinutes } from '@/utils/durationFormatter'

const props = defineProps<{
  isVisible: boolean
  stopName: string
  isLoading: boolean
  hasActiveBuses: boolean
  etaValue: number | string
}>()

defineEmits(['close', 'click'])

const { t } = useI18n()
</script>

<style scoped>
.best-stop-banner-compact {
  flex: 1;
  background: var(--header-bg);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  height: 40px; 
  border-radius: 10px;
  display: flex;
  align-items: center;
  padding: 0 10px;
  box-shadow: 0 4px 12px rgba(0,0,0,0.15);
  border: 1px solid var(--border-color);
  max-width: 100%;
  overflow: hidden;
  pointer-events: auto;
  z-index: 1200;
  min-width: 0;
}

.banner-icon-bg {
  width: 28px;
  height: 28px;
  background: var(--active-color);
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.trigger-text-compact {
  font-size: 0.85rem;
  font-weight: 700;
}

.eta-badge {
  background: var(--bg-secondary);
  padding: 4px 10px;
  border-radius: 8px;
  display: flex;
  align-items: baseline;
  gap: 2px;
  margin-left: 8px;
}

.eta-value {
  font-weight: 900;
  font-size: 1rem;
  color: var(--active-color);
}

.eta-unit {
  font-size: 0.65rem;
  font-weight: 700;
  color: var(--text-secondary);
  text-transform: uppercase;
}

.eta-loader {
  width: 14px;
  height: 14px;
  border: 2px solid rgba(254, 231, 21, 0.2);
  border-top-color: var(--active-color);
  border-radius: 50%;
  animation: spin 1s infinite linear;
}

@keyframes spin { to { transform: rotate(360deg); } }

.banner-slide-enter-active {
  transition: transform 220ms cubic-bezier(0.23, 1, 0.32, 1), opacity 220ms cubic-bezier(0.23, 1, 0.32, 1);
}
.banner-slide-leave-active {
  transition: transform 160ms cubic-bezier(0.23, 1, 0.32, 1), opacity 160ms cubic-bezier(0.23, 1, 0.32, 1);
}
.banner-slide-enter-from, .banner-slide-leave-to {
  transform: translateY(-100%) scale(0.9);
  opacity: 0;
}
</style>
