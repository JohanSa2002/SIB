<script setup lang="ts">
import { onMounted, onUnmounted, ref, computed, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useTaxiStore } from '@/stores/taxi'
import { analyticsService } from '@/services/analyticsService'
import type { Taxi } from '@/types'
import FavoriteButton from '@/components/FavoriteButton.vue'
import AppImage from '@/components/AppImage.vue'
import AuthGuard from '@/components/common/AuthGuard.vue'
import TaxiSkeletonCard from '@/components/transporte/TaxiSkeletonCard.vue'
import TransportFilterSelect from '@/components/transporte/TransportFilterSelect.vue'

const { t } = useI18n()
const taxiStore = useTaxiStore()

const activeTooltip = ref<string | null>(null)

function toggleTooltip(key: string, event: Event) {
  event.stopPropagation()
  activeTooltip.value = activeTooltip.value === key ? null : key
}

const selectedZone = ref('all')
const selectedShift = ref('all')
const onlyEnglish = ref(false)
const searchQuery = ref('')

// Infinite Scroll
const displayLimit = ref(12)
const observerTarget = ref<HTMLElement | null>(null)
let observer: IntersectionObserver | null = null

const zoneOptions = computed(() => [
  { value: 'all', label: t('taxi.allZones') },
  { value: 'Boquete', label: 'Boquete' },
  { value: 'David - Boquete', label: 'David → Boquete' },
  { value: 'Boquete - David', label: 'Boquete → David' },
  { value: 'Aeropuerto - Boquete', label: 'Aeropuerto → Boquete' },
])

const shiftOptions = computed(() => [
  { value: 'all', label: t('common.all'), icon: 'schedule' },
  { value: 'dia', label: t('taxi.dayShift'), icon: 'wb_sunny' },
  { value: 'tarde', label: t('taxi.afternoonShift'), icon: 'wb_twilight' },
  { value: 'noche', label: t('taxi.nightShift'), icon: 'nights_stay' },
])

function fetchData() {
  taxiStore.loadTaxis()
}

function handleRefocus() {
  taxiStore.silentReload()
}

onMounted(async () => {
  analyticsService.logEvent({ event_name: 'screen_view', screen_name: 'TaxisLocales' })
  window.addEventListener('app-refocus', handleRefocus)
  document.addEventListener('click', () => { activeTooltip.value = null })

  observer = new IntersectionObserver((entries) => {
    if (entries[0]?.isIntersecting) {
      displayLimit.value += 12
    }
  }, { rootMargin: '400px' })

  if (observerTarget.value && observer) {
    observer.observe(observerTarget.value)
  }

  if (taxiStore.taxis.length === 0) {
    await fetchData()
  }
})

onUnmounted(() => {
  window.removeEventListener('app-refocus', handleRefocus)
  document.removeEventListener('click', () => { activeTooltip.value = null })
  if (observer) observer.disconnect()
})

watch([selectedZone, selectedShift, onlyEnglish, searchQuery], () => {
  displayLimit.value = 12
})

const filteredTaxis = computed(() => {
  const q = searchQuery.value.trim().toLowerCase()
  return taxiStore.taxis.filter(taxi => {
    const matchesZone = selectedZone.value === 'all' || taxi.corregimiento === selectedZone.value
    const matchesShift = selectedShift.value === 'all' || (taxi.shifts && taxi.shifts.includes(selectedShift.value))
    const matchesEnglish = !onlyEnglish.value || taxi.english_speaking
    const matchesSearch = !q || taxi.owner_name.toLowerCase().includes(q)
    return matchesZone && matchesShift && matchesEnglish && matchesSearch
  })
})

const visibleTaxis = computed(() => filteredTaxis.value.slice(0, displayLimit.value))

const hasActiveFilters = computed(() =>
  selectedZone.value !== 'all' || selectedShift.value !== 'all' || onlyEnglish.value || searchQuery.value.trim() !== ''
)

function clearFilters() {
  selectedZone.value = 'all'
  selectedShift.value = 'all'
  onlyEnglish.value = false
  searchQuery.value = ''
}

const isOnline = (taxi: Taxi) => {
  if (!taxi.shifts) return false
  return taxi.shifts.includes('dia') || taxi.shifts.includes('tarde')
}

const getShiftsDisplay = (taxi: Taxi) => {
  if (!taxi.shifts || taxi.shifts.length === 0) return ''
  return taxi.shifts.map(s => getShiftLabel(s)).join(' · ')
}

const handleCall = (taxi: Taxi) => {
  analyticsService.logEvent({
    event_name: 'taxi_click',
    entity_type: 'taxi',
    entity_id: taxi.id,
    entity_name: taxi.owner_name,
    properties: {
      action: 'call',
      taxi_id: taxi.id,
      plate: taxi.license_plate
    }
  })
  window.location.href = `tel:${taxi.phone_number}`
}

function getShiftLabel(shift: string) {
  if (shift === 'dia') return t('taxi.dayShift')
  if (shift === 'tarde') return t('taxi.afternoonShift')
  if (shift === 'noche') return t('taxi.nightShift')
  return shift
}
</script>

<template>
  <div class="taxis-locales">
    <!-- FILTERS -->
    <div class="filters-wrap">
      <!-- Search -->
      <div class="search-bar">
        <span class="material-icons search-icon notranslate" translate="no" aria-hidden="true">search</span>
        <input
          v-model="searchQuery"
          type="search"
          placeholder="Buscar conductor..."
          class="search-input"
          aria-label="Buscar conductor"
        />
        <button
          v-if="searchQuery"
          class="search-clear"
          @click="searchQuery = ''"
          :aria-label="t('common.clear')"
        >
          <span class="material-icons notranslate" translate="no" aria-hidden="true">close</span>
        </button>
      </div>

      <!-- Dropdowns row -->
      <div class="dropdowns-row">
        <TransportFilterSelect
          v-model="selectedZone"
          :options="zoneOptions"
        />
        <TransportFilterSelect
          v-model="selectedShift"
          :options="shiftOptions"
        />
        <button
          class="lang-pill"
          :class="{ 'lang-pill--active': onlyEnglish }"
          role="switch"
          :aria-checked="onlyEnglish"
          @click="onlyEnglish = !onlyEnglish"
        >
          <span class="material-icons notranslate" translate="no" aria-hidden="true">language</span>
          EN
        </button>
      </div>
    </div>

    <!-- LOADING SKELETONS -->
    <div v-if="taxiStore.isLoading" class="taxis-grid" aria-busy="true" aria-label="Cargando conductores...">
      <TaxiSkeletonCard v-for="n in 6" :key="n" />
    </div>

    <!-- ERROR -->
    <div v-else-if="taxiStore.error" class="state-container" role="alert">
      <span class="material-icons notranslate state-icon state-icon--error" translate="no" aria-hidden="true">error_outline</span>
      <p>{{ taxiStore.error }}</p>
      <button class="retry-btn" @click="taxiStore.loadTaxis()">
        <span class="material-icons notranslate" translate="no" aria-hidden="true">refresh</span>
        {{ t('common.retry') }}
      </button>
    </div>

    <!-- GRID -->
    <AuthGuard
      v-else
      :title="t('discover.auth.title')"
      :message="t('shuttle.auth.message')"
    >
      <div class="taxis-grid" role="list" :aria-label="'Conductores disponibles'">
        <div
          v-for="taxi in visibleTaxis"
          :key="taxi.id"
          v-memo="[taxi.id]"
          class="taxi-card glass-effect"
          role="listitem"
        >
          <div class="card-top">
            <div class="driver-avatar-wrap">
              <div class="driver-avatar" aria-hidden="true">
                <AppImage
                  :src="taxi.image_url"
                  type="taxi"
                  alt=""
                />
              </div>
              <div
                class="driver-status"
                :class="{ 'status-online': isOnline(taxi) }"
                :aria-label="isOnline(taxi) ? 'Disponible' : 'No disponible'"
                role="img"
              ></div>
            </div>

            <div class="driver-info">
              <div class="name-row">
                <h3 class="driver-name">{{ taxi.owner_name }}</h3>
                <div
                  v-if="taxi.is_accessible"
                  class="badge-icon-wrap"
                  @click="toggleTooltip(`${taxi.id}-accessible`, $event)"
                >
                  <span
                    class="material-icons accessible-icon notranslate"
                    translate="no"
                    aria-label="Vehículo accesible"
                    role="img"
                  >accessible</span>
                  <div v-if="activeTooltip === `${taxi.id}-accessible`" class="badge-tooltip">
                    Vehículo adaptado para personas con discapacidad
                  </div>
                </div>
                <div
                  v-if="taxi.has_camera"
                  class="badge-icon-wrap"
                  @click="toggleTooltip(`${taxi.id}-camera`, $event)"
                >
                  <span
                    class="material-icons camera-icon notranslate"
                    translate="no"
                    aria-label="Sistema de vigilancia a bordo"
                    role="img"
                  >videocam</span>
                  <div v-if="activeTooltip === `${taxi.id}-camera`" class="badge-tooltip">
                    Cuenta con sistema de cámara de vigilancia a bordo
                  </div>
                </div>
              </div>
              <div class="driver-meta">
                <div class="rating-stars" :aria-label="`Calificación ${(taxi.rating || 5).toFixed(1)} de 5`">
                  <span class="material-icons star-filled notranslate" translate="no" aria-hidden="true">star</span>
                  <span class="rating-value">{{ (taxi.rating || 5).toFixed(1) }}</span>
                </div>
                <span class="meta-dot" aria-hidden="true">·</span>
                <span class="shift-badge">{{ getShiftsDisplay(taxi) }}</span>
              </div>
            </div>

            <div class="fav-icon-wrapper">
              <FavoriteButton
                item-type="taxi"
                :item-id="taxi.id"
                :item-name="taxi.owner_name"
                :item-image="taxi.image_url || undefined"
              />
            </div>
          </div>

          <div class="card-details">
            <div class="detail-item" v-if="taxi.corregimiento">
              <span class="material-icons detail-icon notranslate" translate="no" aria-hidden="true">location_on</span>
              <span class="detail-text">{{ taxi.corregimiento }}</span>
            </div>
            <div class="detail-item" v-if="taxi.vehicle_type">
              <span class="material-icons detail-icon notranslate" translate="no" aria-hidden="true">local_taxi</span>
              <span class="detail-text">{{ taxi.vehicle_type }}</span>
            </div>
            <div class="detail-item" v-if="taxi.english_speaking">
              <span class="material-icons detail-icon notranslate" translate="no" aria-hidden="true">g_translate</span>
              <span class="detail-text">{{ t('taxi.englishLabel') }}</span>
            </div>
          </div>

          <div class="card-actions">
            <a
              :href="`tel:${taxi.phone_number}`"
              class="call-btn"
              :aria-label="`Llamar a ${taxi.owner_name}, ${taxi.phone_number}`"
              @click="handleCall(taxi)"
            >
              <span class="material-icons notranslate" translate="no" aria-hidden="true">phone_in_talk</span>
              <div class="btn-content">
                <span class="btn-label">{{ t('taxi.callNow') }}</span>
                <span class="btn-subtext">{{ taxi.phone_number }}</span>
              </div>
            </a>
          </div>
        </div>

        <!-- Infinite Scroll Trigger -->
        <div ref="observerTarget" class="scroll-trigger" aria-hidden="true"></div>

        <!-- EMPTY STATE -->
        <div v-if="filteredTaxis.length === 0" class="empty-state" role="status">
          <span class="material-icons notranslate empty-icon" translate="no" aria-hidden="true">no_accounts</span>
          <p class="empty-title">{{ t('taxi.noTaxisAvailable') }}</p>
          <button v-if="hasActiveFilters" class="clear-filters-btn" @click="clearFilters">
            <span class="material-icons notranslate" translate="no" aria-hidden="true">filter_alt_off</span>
            {{ t('common.clear') }}
          </button>
        </div>
      </div>
    </AuthGuard>
  </div>
</template>

<style scoped>
/* FILTERS */
.filters-wrap {
  padding: 0 1rem 0.75rem;
  display: flex;
  flex-direction: column;
  gap: 0.625rem;
}

.search-bar {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  background: var(--bg-secondary);
  border: 1.5px solid var(--border-color);
  border-radius: 0.875rem;
  padding: 0 0.875rem;
  transition: border-color 0.18s ease;
  min-height: 44px;
}

.search-bar:focus-within {
  border-color: var(--active-color);
  box-shadow: 0 0 0 3px rgba(254, 231, 21, 0.12);
}

.search-icon {
  color: var(--text-secondary);
  font-size: 1.25rem;
  flex-shrink: 0;
}

.search-input {
  flex: 1;
  background: transparent;
  border: none;
  outline: none;
  color: var(--text-primary);
  font-size: 0.9375rem;
  font-weight: 600;
  padding: 0.625rem 0;
}

.search-input::placeholder {
  color: var(--text-secondary);
  font-weight: 500;
}

.search-clear {
  background: none;
  border: none;
  color: var(--text-secondary);
  cursor: pointer;
  display: flex;
  align-items: center;
  padding: 4px;
  border-radius: 50%;
  min-width: 28px;
  min-height: 28px;
  justify-content: center;
}

.search-clear:hover {
  background: var(--bg-primary);
}

.dropdowns-row {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-wrap: wrap;
}

.lang-pill {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  padding: 0 0.75rem;
  height: 38px;
  background: var(--bg-secondary);
  border: 1.5px solid var(--border-color);
  border-radius: 99px;
  font-weight: 700;
  font-size: 0.8125rem;
  color: var(--text-secondary);
  cursor: pointer;
  transition: border-color 0.15s ease, background 0.15s ease, color 0.15s ease;
  white-space: nowrap;
}

.lang-pill--active {
  background: rgba(254, 231, 21, 0.1);
  border-color: var(--active-color);
  color: var(--text-primary);
}

.lang-pill:focus-visible {
  outline: 2px solid var(--active-color);
  outline-offset: 2px;
}

/* GRID */
.taxis-grid {
  display: grid;
  grid-template-columns: 1fr;
  gap: 1rem;
  padding: 0.5rem 1rem 1.5rem;
}

@media (min-width: 640px) {
  .taxis-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}

@media (min-width: 1024px) {
  .taxis-grid {
    grid-template-columns: repeat(3, 1fr);
  }
}

/* CARD */
.taxi-card {
  border-radius: 1.5rem;
  padding: 1.25rem;
  border: 1px solid var(--border-color);
  transition: transform 0.25s ease, box-shadow 0.25s ease, border-color 0.25s ease;
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
  background: var(--card-bg);
  cursor: default;
}

@media (hover: hover) {
  .taxi-card:hover {
    transform: translateY(-6px);
    border-color: var(--active-color);
    box-shadow: 0 16px 36px rgba(0, 0, 0, 0.18);
  }
}

.card-top {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.driver-avatar-wrap {
  position: relative;
  flex-shrink: 0;
}

.driver-avatar {
  width: 56px;
  height: 56px;
  border-radius: 1rem;
  overflow: hidden;
  background: var(--bg-secondary);
  border: 2px solid var(--border-color);
}

.driver-avatar img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.driver-status {
  position: absolute;
  bottom: -2px;
  right: -2px;
  width: 14px;
  height: 14px;
  border-radius: 50%;
  background: #94a3b8;
  border: 3px solid var(--card-bg);
}

.status-online {
  background: #22c55e;
}

.driver-info {
  flex: 1;
  min-width: 0;
}

.name-row {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin-bottom: 0.25rem;
  overflow: visible;
}

.driver-name {
  margin: 0;
  font-size: 1.0625rem;
  font-weight: 800;
  color: var(--text-primary);
  line-height: 1.2;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.badge-icon-wrap {
  position: relative;
  flex-shrink: 0;
  cursor: pointer;
}

.accessible-icon {
  font-size: 1.125rem;
  color: #3b82f6;
  display: block;
}

.camera-icon {
  font-size: 1.125rem;
  color: #8b5cf6;
  display: block;
}

.badge-tooltip {
  position: absolute;
  bottom: calc(100% + 6px);
  left: 50%;
  transform: translateX(-50%);
  background: var(--bg-primary, #1a1a2e);
  color: var(--text-primary);
  border: 1px solid var(--border-color);
  border-radius: 0.625rem;
  padding: 0.375rem 0.625rem;
  font-size: 0.75rem;
  font-weight: 600;
  white-space: nowrap;
  z-index: 10;
  pointer-events: none;
  box-shadow: 0 4px 12px rgba(0,0,0,0.2);
}

.badge-tooltip::after {
  content: '';
  position: absolute;
  top: 100%;
  left: 50%;
  transform: translateX(-50%);
  border: 5px solid transparent;
  border-top-color: var(--border-color);
}

.driver-meta {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.rating-stars {
  display: flex;
  align-items: center;
  gap: 0.25rem;
}

.star-filled {
  color: var(--active-color);
  font-size: 1rem;
}

.rating-value {
  font-size: 0.875rem;
  font-weight: 800;
  color: var(--text-primary);
}

.meta-dot {
  color: var(--text-secondary);
  opacity: 0.5;
}

.shift-badge {
  font-size: 0.75rem;
  font-weight: 700;
  color: var(--text-secondary);
  text-transform: capitalize;
}

.fav-icon-wrapper {
  flex-shrink: 0;
}

.card-details {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}

.detail-item {
  display: flex;
  align-items: center;
  gap: 0.375rem;
  background: var(--bg-secondary);
  padding: 0.375rem 0.75rem;
  border-radius: 0.75rem;
  font-size: 0.8125rem;
  font-weight: 700;
  color: var(--text-secondary);
}

.detail-icon {
  font-size: 1rem;
  color: var(--active-color);
}

.card-actions {
  margin-top: auto;
}

.call-btn {
  display: flex;
  align-items: center;
  gap: 0.875rem;
  width: 100%;
  padding: 0.75rem 1.25rem;
  background: var(--active-color);
  color: #101820;
  border-radius: 1.125rem;
  text-decoration: none;
  transition: transform 0.18s ease, box-shadow 0.18s ease;
  box-shadow: 0 4px 15px rgba(254, 231, 21, 0.2);
  min-height: 52px;
}

.call-btn:focus-visible {
  outline: 2px solid #101820;
  outline-offset: 2px;
}

@media (hover: hover) {
  .call-btn:hover {
    transform: scale(1.02);
    box-shadow: 0 6px 20px rgba(254, 231, 21, 0.35);
  }
}

.call-btn:active {
  transform: scale(0.97);
}

.call-btn .material-icons {
  font-size: 1.5rem;
}

.btn-content {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
}

.btn-label {
  font-size: 0.9375rem;
  font-weight: 900;
  line-height: 1;
}

.btn-subtext {
  font-size: 0.75rem;
  font-weight: 700;
  opacity: 0.7;
}

/* STATES */
.scroll-trigger {
  height: 40px;
  width: 100%;
  grid-column: 1 / -1;
}

.empty-state {
  grid-column: 1 / -1;
  text-align: center;
  padding: 3.5rem 2rem;
  color: var(--text-secondary);
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
}

.empty-icon {
  font-size: 3.5rem;
  opacity: 0.4;
}

.empty-title {
  font-size: 1rem;
  font-weight: 600;
  margin: 0;
}

.clear-filters-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.625rem 1.25rem;
  background: var(--bg-secondary);
  border: 1.5px solid var(--border-color);
  border-radius: 99px;
  font-weight: 700;
  font-size: 0.875rem;
  color: var(--text-primary);
  cursor: pointer;
  transition: border-color 0.18s ease, background 0.18s ease;
  min-height: 44px;
}

.clear-filters-btn:hover {
  border-color: var(--active-color);
}

.state-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 4rem 2rem;
  gap: 1rem;
  text-align: center;
}

.state-icon {
  font-size: 3rem;
}

.state-icon--error {
  color: #ef4444;
}

.retry-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1.5rem;
  background: var(--active-color);
  color: #101820;
  border: none;
  border-radius: 99px;
  font-weight: 800;
  cursor: pointer;
  transition: transform 0.15s ease;
  min-height: 44px;
}

.retry-btn:active {
  transform: scale(0.97);
}

@media (prefers-reduced-motion: reduce) {
  .taxi-card,
  .call-btn,
  .lang-pill,
  .search-bar,
  .retry-btn,
  .clear-filters-btn {
    transition: none;
  }
}
</style>
