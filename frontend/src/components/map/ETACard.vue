<template>
  <Transition name="sheet-ui">
    <div v-if="isOpen" class="fixed inset-x-0 bottom-0 z-[9999] sm:max-w-md sm:mx-auto">
    <!-- Overlay transparente oscuro en fondo -->
    <div class="fixed inset-0 bg-black/40 transition-opacity" @click="handleDismiss"></div>

    <!-- Bottom Sheet container -->
    <div 
      ref="sheetRef"
      class="relative bg-white dark:bg-gray-900 rounded-t-3xl shadow-2xl p-5 transform flex flex-col gap-4 max-h-[92vh] overflow-y-auto"
      :style="{
        transform: `translateY(${dragY}px)`,
        transition: isDragging ? 'none' : 'transform 0.3s ease-out'
      }"
      @touchstart="onTouchStart"
      @touchmove="onTouchMove"
      @touchend="onTouchEnd"
    >
      <!-- Pestaña de arrastre (visual + funcional) -->
      <div
        class="absolute top-3 left-1/2 -translate-x-1/2 w-12 h-1.5 bg-gray-300 dark:bg-gray-600 rounded-full cursor-grab active:cursor-grabbing"
        @touchstart="onTouchStart"
      ></div>

      <!-- Indicador visual de que se puede arrastrar -->
      <p class="text-center text-[10px] text-gray-400 mt-1 mb-0 pointer-events-none">
        Desliza hacia abajo para minimizar
      </p>

      <!-- Tooltip informativo en la esquina superior derecha -->
      <div class="absolute top-4 right-5 z-20">
        <button 
          @click="showTooltip = !showTooltip"
          class="flex items-center justify-center w-8 h-8 rounded-full bg-gray-100 dark:bg-gray-800 text-gray-500 hover:bg-gray-200 dark:hover:bg-gray-700 transition-colors"
        >
          <span class="material-icons text-xl notranslate" translate="no">info</span>
        </button>
        
        <!-- Contenido del Tooltip -->
        <Transition name="fade">
          <div 
            v-if="showTooltip" 
            class="absolute top-10 right-0 w-64 p-4 bg-gray-900/95 dark:bg-white/95 text-white dark:text-gray-900 rounded-2xl shadow-2xl backdrop-blur-sm text-[11px] leading-relaxed border border-white/20 dark:border-gray-200 pointer-events-auto"
          >
            <div class="flex items-start gap-2 mb-2">
              <span class="material-icons text-yellow-400 text-sm notranslate" translate="no">warning</span>
              <span class="font-bold uppercase tracking-wider text-[10px]">Información de horarios</span>
            </div>
            <p class="opacity-90">
              Este es un tiempo estimado basado en la velocidad promedio. <strong>No existe rastreo GPS en tiempo real.</strong>
            </p>
            <p class="mt-2 opacity-90">
              El tráfico y paradas intermedias pueden alterar el tiempo de llegada dramáticamente.
            </p>
            <!-- Flecha del tooltip -->
            <div class="absolute -top-1.5 right-3.5 w-3 h-3 bg-gray-900/95 dark:bg-white/95 rotate-45 border-l border-t border-white/20 dark:border-gray-200"></div>
          </div>
        </Transition>
      </div>

      <!-- Cabecera de la parada -->
      <div v-if="stopName && !isLoading" class="mt-4 flex items-start gap-4 pb-4 border-b border-gray-100 dark:border-gray-800">
        <div class="bg-blue-100 dark:bg-blue-900/40 p-3 rounded-2xl flex-shrink-0">
          <span class="material-icons text-blue-600 dark:text-blue-400 text-3xl notranslate" translate="no">place</span>
        </div>
        <div class="flex-1">
          <h3 class="text-sm font-bold text-gray-500 dark:text-gray-400 uppercase tracking-wider mb-1">Tu parada asignada</h3>
          <h2 class="text-xl font-black text-gray-900 dark:text-white leading-tight">
            {{ stopName }}
          </h2>
          <div class="flex items-center gap-2 mt-2 text-sm text-gray-600 dark:text-gray-300 font-medium">
            <span class="material-icons text-sm text-gray-400 notranslate" translate="no">directions_walk</span>
            A {{ Math.round(walkDuration / 60) }} min caminando
            <span class="text-gray-300 dark:text-gray-600">•</span>
            {{ Math.round(walkDistance) }} metros
          </div>
        </div>
      </div>

      <!-- Contenido de buses -->
      <div class="flex flex-col gap-2 py-1">
        <!-- Estado de carga -->
        <div v-if="isLoading" class="flex flex-col items-center justify-center py-8">
          <div class="w-10 h-10 border-4 border-blue-500 border-t-transparent rounded-full animate-spin"></div>
          <span class="mt-4 text-gray-500 dark:text-gray-400 font-medium animate-pulse">
            {{ stopName ? 'Calculando llegada...' : 'Cargando datos de ruta...' }}
          </span>
        </div>

        <!-- Sin servicio -->
        <div v-else-if="buses.length === 0" class="p-6 text-center">
          <span class="material-icons text-4xl text-gray-300 mb-2 notranslate" translate="no">event_busy</span>
          <p class="text-gray-500 dark:text-gray-400 font-medium italic">
            {{ t('schedules.noSchedules') }}
          </p>
        </div>

        <!-- Lista de llegadas (Próximos + Pasado) -->
        <template v-else>
          <div 
            v-for="bus in displayBuses" 
            :key="bus.horario_id"
            class="group bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-2xl p-3 flex items-center justify-between transition-[background-color,box-shadow,opacity,filter] duration-200"
            :class="{ 
              'ring-2 ring-green-500/50 dark:ring-green-400/50 bg-green-50/30 dark:bg-green-900/10': bus.estado === 'en_camino',
              'opacity-55 grayscale': bus.estado === 'pasó'
            }"
          >
            <div class="flex items-center gap-3">
              <!-- Icono dinámico según estado -->
              <div 
                class="w-10 h-10 rounded-full flex items-center justify-center text-white shrink-0"
                :class="{
                  'bg-green-500': bus.estado === 'en_camino',
                  'bg-blue-500': bus.estado === 'próximo',
                  'bg-gray-400 dark:bg-gray-600': bus.estado === 'pasó'
                }"
              >
                <span class="material-icons text-[20px] notranslate" translate="no">{{ bus.estado === 'pasó' ? 'history' : 'directions_bus' }}</span>
              </div>
              
              <div class="flex flex-col">
                <span class="text-xs font-bold text-gray-900 dark:text-white line-clamp-1">
                  {{ bus.label }}
                </span>
                <div class="flex flex-col gap-0">
                  <span class="text-[11px] font-semibold text-gray-500 dark:text-gray-400 flex items-center gap-1">
                    <span class="material-icons notranslate" style="font-size: 12px" translate="no">schedule</span>
                    {{ (bus.estado === 'en_camino' || bus.estado === 'pasó') ? 'Salió' : 'Sale' }} {{ bus.hora_salida }}
                  </span>
                  <span class="text-[10px] font-medium text-gray-500 dark:text-gray-400 pl-4">
                    <span v-if="bus.estado === 'pasó'">Pasó ~</span>
                    <span v-else>Llega ~</span>
                    {{ bus.horaLlegadaParada }}
                  </span>
                </div>
              </div>
            </div>

            <div class="flex flex-col items-end text-right shrink-0 ml-2">
              <!-- ETA -->
              <div v-if="bus.estado !== 'pasó'" class="text-xl font-black text-gray-900 dark:text-white flex items-baseline gap-0.5" :class="{ 'text-green-600 dark:text-green-400': bus.estado === 'en_camino' }">
                <span>~{{ formatDurationMinutes(bus.etaMinutos) }}</span>
                <span class="text-xs font-bold text-gray-500 dark:text-gray-400">min</span>
              </div>
              <!-- Para pasó: mostrar cuántos minutos hace -->
              <div v-else class="text-xl font-black text-gray-400 dark:text-gray-500 flex items-baseline gap-0.5">
                <span>{{ Math.abs(bus.etaMinutos) }}</span>
                <span class="text-xs font-bold text-gray-400 dark:text-gray-500">min</span>
              </div>
              
              <!-- Badges de estado -->
              <div class="mt-0.5">
                <span v-if="bus.estado === 'en_camino'" class="inline-flex items-center gap-1 px-2 py-0.5 rounded-lg bg-green-100 dark:bg-green-900/40 text-green-700 dark:text-green-400 text-[9px] font-black uppercase tracking-wider">
                  <span class="w-1.5 h-1.5 bg-green-500 rounded-full animate-ping"></span>
                  En Vía
                </span>
                <span v-else-if="bus.estado === 'próximo'" class="inline-flex px-2 py-0.5 rounded-lg bg-blue-100 dark:bg-blue-900/40 text-blue-700 dark:text-blue-400 text-[9px] font-black uppercase tracking-wider">
                  Programado
                </span>
                <span v-else class="inline-flex px-2 py-0.5 rounded-lg bg-gray-100 dark:bg-gray-800 text-gray-400 dark:text-gray-500 text-[9px] font-black uppercase tracking-wider">
                  Hace poco
                </span>
              </div>
            </div>
          </div>
        </template>
      </div>

      <!-- Disclaimer removed from bottom and moved to tooltip bubble -->
    </div>
  </div>
</Transition>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue';
import { useI18n } from 'vue-i18n';
import type { BusETA } from '@/composables/useETA';
import { formatDurationMinutes } from '@/utils/durationFormatter';

const { t } = useI18n();

const props = defineProps<{
  isOpen: boolean;
  stopName: string;
  walkDistance: number;
  walkDuration: number; // en segundos
  buses: BusETA[];
  isLoading: boolean;
}>();

const emit = defineEmits<{
  (e: 'close'): void;        // drag hacia abajo → pasar a fase navigating (minimizar)
  (e: 'refresh'): void;
}>();

// Tooltip state
const showTooltip = ref(false);

// Categorización de buses
const upcomingBuses = computed(() => props.buses.filter(b => b.estado !== 'pasó'));
const lastPastBus = computed(() => {
  const pastBuses = props.buses.filter(b => b.estado === 'pasó');
  // useETA ordena pasó descendente (más reciente primero), tomamos [0]
  return pastBuses.length > 0 ? pastBuses[0] : null;
});

const displayBuses = computed(() => {
  const result = [];
  // Agregamos los dos próximos
  if (upcomingBuses.value[0]) result.push({ ...upcomingBuses.value[0], label: 'Bus más cercano' });
  if (upcomingBuses.value[1]) result.push({ ...upcomingBuses.value[1], label: 'Siguiente bus' });
  // Agregamos el que ya pasó
  if (lastPastBus.value) result.push({ ...lastPastBus.value, label: 'Bus anterior' });
  return result;
});

// ── DRAG TO DISMISS ──────────────────────────────────
const sheetRef = ref<HTMLElement | null>(null);
const dragY = ref(0);           // desplazamiento actual del drag
const isDragging = ref(false);
const startY = ref(0);
const DISMISS_THRESHOLD = 0.30; // 30% de la altura = cerrar

let intervalId: number | undefined;

function onTouchStart(e: TouchEvent) {
  startY.value = e.touches[0]?.clientY ?? 0;
  isDragging.value = true;
  dragY.value = 0;
}

function onTouchMove(e: TouchEvent) {
  if (!isDragging.value) return;
  const delta = (e.touches[0]?.clientY ?? 0) - startY.value;
  // Solo permitir arrastrar hacia ABAJO (delta positivo)
  if (delta > 0) {
    dragY.value = delta;
    e.preventDefault(); // evitar scroll del contenido mientras arrastra
  }
}

function onTouchEnd() {
  if (!isDragging.value) return;
  isDragging.value = false;

  const sheetHeight = sheetRef.value?.offsetHeight ?? 400;
  const draggedRatio = dragY.value / sheetHeight;

  if (draggedRatio >= DISMISS_THRESHOLD) {
    handleDismiss();
  }
  dragY.value = 0;
}

function handleDismiss() {
  emit('close'); // 'close' en ETACard = drag dismiss = pasar a fase 'navigating'
}

onMounted(() => {
  // Refresca el panel de ETAs cada 60 segundos
  intervalId = window.setInterval(() => {
    emit('refresh');
  }, 60000);
});

onUnmounted(() => {
  if (intervalId) {
    clearInterval(intervalId);
  }
});
</script>

<style scoped>
/* Transición de entrada/salida (Slide up de abajo hacia arriba per "Fluid Interfaces") */
.sheet-ui-enter-active {
  transition: transform 300ms cubic-bezier(0.32, 0.72, 0, 1), opacity 300ms cubic-bezier(0.32, 0.72, 0, 1);
}
.sheet-ui-leave-active {
  transition: transform 200ms cubic-bezier(0.16, 1, 0.3, 1), opacity 200ms cubic-bezier(0.16, 1, 0.3, 1);
}

.sheet-ui-enter-from,
.sheet-ui-leave-to {
  transform: translateY(100%);
  opacity: 0;
}

.sheet-ui-enter-to,
.sheet-ui-leave-from {
  transform: translateY(0);
  opacity: 1;
}

/* Transición extra para el overlay */
.fixed.inset-0 {
  transition: opacity 250ms ease;
}

/* Transición para el Tooltip (anclado al botón de info, esquina superior derecha) */
.fade-enter-active,
.fade-leave-active {
  transition: transform 150ms ease-out, opacity 150ms ease-out;
  transform-origin: top right;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
  transform: translateY(6px) scale(0.95);
}

@media (prefers-reduced-motion: reduce) {
  .sheet-ui-enter-from,
  .sheet-ui-leave-to,
  .fade-enter-from,
  .fade-leave-to {
    transform: none;
  }
}
</style>
