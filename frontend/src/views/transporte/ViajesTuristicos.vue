<script setup lang="ts">
import { onMounted, onUnmounted, ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { useShuttleStore } from '@/stores/shuttle'
import AuthGuard from '@/components/common/AuthGuard.vue'
import { analyticsService } from '@/services/analyticsService'
import ShuttleSkeletonCard from '@/components/transporte/ShuttleSkeletonCard.vue'
import DelayedVideoMedia from '@/components/DelayedVideoMedia.vue'

const { t } = useI18n()
const shuttleStore = useShuttleStore()
const router = useRouter()

const shuttleCategoryFilter = ref('all')
const shuttleTypeFilter = ref('all')

const categoryOptions = computed(() => [
  { value: 'all',             label: t('shuttle.allAreas'),        icon: 'grid_view' },
  { value: 'local',           label: t('shuttle.local'),           icon: 'place' },
  { value: 'interprovincial', label: t('shuttle.interprovincial'), icon: 'route' },
])

const typeOptions = computed(() => [
  { value: 'all',        label: t('common.all'),        icon: 'swap_horiz' },
  { value: 'one_way',    label: t('shuttle.oneWay'),    icon: 'arrow_forward' },
  { value: 'round_trip', label: t('shuttle.roundTrip'), icon: 'sync_alt' },
  { value: 'both',       label: t('shuttle.both'),      icon: 'directions' },
])

const TRIP_TYPE_META: Record<string, { icon: string; label: string; cls: string }> = {
  one_way:    { icon: 'arrow_forward', label: 'Ida',  cls: 'badge--one-way' },
  round_trip: { icon: 'sync_alt',      label: 'A/R',  cls: 'badge--round'   },
  both:       { icon: 'swap_horiz',    label: 'Flex', cls: 'badge--both'    },
}

const filteredShuttles = computed(() =>
  shuttleStore.shuttles.filter(s => {
    const cat  = shuttleCategoryFilter.value === 'all' || s.category === shuttleCategoryFilter.value
    const type = shuttleTypeFilter.value      === 'all' || s.trip_type === shuttleTypeFilter.value
    return cat && type
  })
)

const hasActiveFilters = computed(() =>
  shuttleCategoryFilter.value !== 'all' || shuttleTypeFilter.value !== 'all'
)

function clearFilters() {
  shuttleCategoryFilter.value = 'all'
  shuttleTypeFilter.value = 'all'
}

function verDetalle(id: string, name: string) {
  analyticsService.logEvent({ event_name: 'view_details', entity_type: 'shuttle', entity_id: id, entity_name: name })
  router.push({ name: 'ShuttleDetalle', params: { id } })
}

function handleRefocus() { shuttleStore.silentReload() }

onMounted(async () => {
  analyticsService.logEvent({ event_name: 'screen_view', screen_name: 'ViajesTuristicos' })
  window.addEventListener('app-refocus', handleRefocus)
  await shuttleStore.loadShuttles()
})

onUnmounted(() => window.removeEventListener('app-refocus', handleRefocus))
</script>

<template>
  <div class="viajes-turisticos">

    <!-- ── FILTER PILLS ── -->
    <div class="filters-block">
      <div class="pills-row">
        <button
          v-for="opt in categoryOptions"
          :key="opt.value"
          class="pill"
          :class="{ 'pill--active': shuttleCategoryFilter === opt.value }"
          @click="shuttleCategoryFilter = opt.value"
        >
          <span class="material-icons pill-icon notranslate" translate="no">{{ opt.icon }}</span>
          <span>{{ opt.label }}</span>
        </button>
      </div>
      <div class="pills-row pills-row--type">
        <button
          v-for="opt in typeOptions"
          :key="opt.value"
          class="pill pill--sm"
          :class="{ 'pill--active': shuttleTypeFilter === opt.value }"
          @click="shuttleTypeFilter = opt.value"
        >
          <span class="material-icons pill-icon notranslate" translate="no">{{ opt.icon }}</span>
          <span>{{ opt.label }}</span>
        </button>
      </div>
    </div>

    <!-- ── LOADING ── -->
    <div v-if="shuttleStore.isLoading" class="shuttles-grid" aria-busy="true">
      <ShuttleSkeletonCard v-for="n in 4" :key="n" />
    </div>

    <!-- ── ERROR ── -->
    <div v-else-if="shuttleStore.error" class="state-container" role="alert">
      <span class="material-icons notranslate state-icon state-icon--error" translate="no">error_outline</span>
      <p>{{ shuttleStore.error }}</p>
      <button class="retry-btn" @click="shuttleStore.loadShuttles()">
        <span class="material-icons notranslate" translate="no">refresh</span>
        {{ t('common.retry') }}
      </button>
    </div>

    <!-- ── GRID ── -->
    <AuthGuard
      v-else
      :title="t('shuttle.auth.title') || 'Viajes Exclusivos'"
      :message="t('shuttle.auth.message') || 'Regístrate para reservar tus viajes, ver horarios detallados y tarifas de grupo.'"
    >
      <div class="shuttles-grid" role="list">
        <article
          v-for="(shuttle, idx) in filteredShuttles"
          :key="shuttle.id"
          class="shuttle-card"
          :style="{ '--i': idx % 6 }"
          role="listitem"
          :aria-label="`${shuttle.origin} a ${shuttle.destination}${shuttle.company_name ? ', ' + shuttle.company_name : ''}`"
          tabindex="0"
          @click="verDetalle(shuttle.id, shuttle.company_name || `${shuttle.origin}-${shuttle.destination}`)"
          @keydown.enter="verDetalle(shuttle.id, shuttle.company_name || `${shuttle.origin}-${shuttle.destination}`)"
        >
          <!-- ── IMAGE / VIDEO ── -->
          <div class="card-img-wrap" aria-hidden="true">
            <DelayedVideoMedia
              :videoUrl="shuttle.video_url"
              :imageUrl="shuttle.image_url"
              type="shuttle"
              alt=""
              imgClass="card-img"
            />
            <div class="card-img-gradient"></div>

            <div v-if="shuttle.company_name" class="company-tag">
              <span class="material-icons notranslate" translate="no" style="font-size:0.8rem">business</span>
              {{ shuttle.company_name }}
            </div>

            <div
              v-if="TRIP_TYPE_META[shuttle.trip_type]"
              class="trip-badge"
              :class="TRIP_TYPE_META[shuttle.trip_type]?.cls"
            >
              <span class="material-icons notranslate" translate="no" style="font-size:0.7rem">{{ TRIP_TYPE_META[shuttle.trip_type]?.icon }}</span>
              {{ TRIP_TYPE_META[shuttle.trip_type]?.label }}
            </div>
          </div>

          <!-- ── BODY ── -->
          <div class="card-body">

            <!-- Route visual: ● Origen ─── ⏱ ─── ● Destino -->
            <div class="route-visual">
              <div class="route-point">
                <span class="route-dot"></span>
                <span class="route-city">{{ shuttle.origin }}</span>
              </div>
              <div class="route-connector">
                <div class="connector-line"></div>
                <span v-if="shuttle.estimated_duration" class="duration-chip">
                  <span class="material-icons notranslate" translate="no" style="font-size:0.625rem">schedule</span>
                  {{ shuttle.estimated_duration }}
                </span>
                <div class="connector-line"></div>
              </div>
              <div class="route-point route-point--dest">
                <span class="route-dot route-dot--dest"></span>
                <span class="route-city">{{ shuttle.destination }}</span>
              </div>
            </div>

            <!-- Vehicle type -->
            <div class="vehicle-chip">
              <span class="material-icons notranslate" translate="no" style="font-size:0.875rem;color:var(--accent-text)">directions_bus</span>
              {{ shuttle.vehicle_type }}
            </div>

            <!-- Footer -->
            <div class="card-footer">
              <div class="price-block">
                <span class="price-label">{{ t('shuttle.from') || 'Desde' }}</span>
                <span class="price-val">${{ shuttle.price_per_person }}</span>
              </div>
              <div class="cta-circle" aria-hidden="true">
                <span class="material-icons notranslate" translate="no">chevron_right</span>
              </div>
            </div>
          </div>
        </article>

        <!-- ── EMPTY ── -->
        <div v-if="filteredShuttles.length === 0" class="empty-state" role="status">
          <span class="material-icons notranslate empty-icon" translate="no">directions_bus_filled</span>
          <p class="empty-title">{{ t('shuttle.noShuttles') }}</p>
          <button v-if="hasActiveFilters" class="clear-filters-btn" @click="clearFilters">
            <span class="material-icons notranslate" translate="no">filter_alt_off</span>
            {{ t('common.clear') }}
          </button>
        </div>
      </div>
    </AuthGuard>
  </div>
</template>

<style scoped>
.viajes-turisticos { padding-bottom: 2rem; }

/* ── PILLS ── */
.filters-block {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border-color);
  padding: 0.625rem 0 0;
  display: flex;
  flex-direction: column;
}

.pills-row {
  display: flex;
  justify-content: center;
  gap: 0.5rem;
  padding: 0 0.5rem 0.5rem;
  overflow-x: auto;
  scrollbar-width: none;
  -ms-overflow-style: none;
}
.pills-row::-webkit-scrollbar { display: none; }
.pills-row--type {
  border-top: 1px solid var(--border-color);
  padding-top: 0.5rem;
}

.pill {
  display: inline-flex;
  align-items: center;
  gap: 0.3rem;
  padding: 0.45rem 0.875rem;
  background: var(--bg-primary);
  border: 1.5px solid var(--border-color);
  border-radius: 99px;
  font-size: 0.8125rem;
  font-weight: 700;
  color: var(--text-secondary);
  cursor: pointer;
  font-family: inherit;
  white-space: nowrap;
  flex-shrink: 0;
  transition: background 0.18s, border-color 0.18s, color 0.18s, transform 0.1s;
}
.pill--sm { padding: 0.35rem 0.75rem; font-size: 0.75rem; }
.pill-icon { font-size: 0.9375rem !important; line-height: 1; }
.pill:active { transform: scale(0.92); }
.pill--active {
  background: var(--active-bg);
  border-color: var(--accent-text);
  color: var(--accent-text);
}

/* ── GRID ── */
.shuttles-grid {
  display: grid;
  grid-template-columns: minmax(0, 1fr);
  gap: 1rem;
  padding: 1rem 1rem 1.5rem;
}
@media (min-width: 480px) {
  .shuttles-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 1.125rem; }
}
@media (min-width: 1024px) {
  .shuttles-grid { grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 1.5rem; }
}

/* ── CARD ── */
@keyframes card-in {
  from { opacity: 0; transform: translateY(10px); }
  to   { opacity: 1; transform: translateY(0); }
}

.shuttle-card {
  border-radius: 1.25rem;
  overflow: hidden;
  border: 1px solid var(--border-color);
  background: var(--card-bg);
  cursor: pointer;
  display: flex;
  flex-direction: column;
  transition: transform 0.25s ease, box-shadow 0.25s ease, border-color 0.25s ease;
  animation: card-in 300ms var(--ease-out) both;
  animation-delay: calc(var(--i, 0) * 45ms);
}
.shuttle-card:focus-visible {
  outline: 2px solid var(--accent-text);
  outline-offset: 2px;
}
@media (hover: hover) {
  .shuttle-card:hover {
    transform: translateY(-4px);
    border-color: var(--accent-text);
    box-shadow: 0 16px 36px rgba(0,0,0,0.22), 0 0 0 1px var(--accent-text);
  }
  .shuttle-card:hover .cta-circle {
    background: var(--active-color);
    color: #101820;
    border-color: var(--accent-text);
    transform: rotate(-45deg);
  }
  .shuttle-card:hover .card-img { transform: scale(1.06); }
}

/* ── IMAGE ── */
.card-img-wrap {
  position: relative;
  width: 100%;
  aspect-ratio: 3/2;
  overflow: hidden;
}
.card-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 8s linear;
}
.card-img-gradient {
  position: absolute;
  inset: 0;
  background: linear-gradient(to bottom, transparent 40%, rgba(0,0,0,0.5) 100%);
}

.company-tag {
  position: absolute;
  top: 0.75rem;
  left: 0.75rem;
  background: rgba(0,0,0,0.65);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  padding: 0.25rem 0.625rem;
  border-radius: 0.625rem;
  color: #fff;
  font-size: 0.6875rem;
  font-weight: 700;
  display: flex;
  align-items: center;
  gap: 0.3rem;
  border: 1px solid rgba(255,255,255,0.18);
}

.trip-badge {
  position: absolute;
  top: 0.75rem;
  right: 0.75rem;
  font-size: 0.625rem;
  font-weight: 900;
  letter-spacing: 0.04em;
  padding: 3px 8px;
  border-radius: 6px;
  display: flex;
  align-items: center;
  gap: 3px;
  text-transform: uppercase;
}
.badge--one-way  { background: #3b82f6; color: #fff; }
.badge--round    { background: #10b981; color: #fff; }
.badge--both     { background: var(--active-color); color: #101820; }

/* ── BODY ── */
.card-body {
  padding: 1rem;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  flex: 1;
}

/* ── ROUTE VISUAL ── */
.route-visual {
  display: flex;
  align-items: center;
  gap: 0;
  width: 100%;
}

.route-point {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 4px;
  flex: 0 0 auto;
  max-width: 36%;
  min-width: 0;
}
.route-point--dest { align-items: flex-end; }

.route-dot {
  display: block;
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: var(--active-color);
  box-shadow: 0 0 0 3px rgba(254,231,21,0.2);
  flex-shrink: 0;
}
.route-dot--dest {
  background: var(--text-secondary);
  box-shadow: none;
}

.route-city {
  font-size: 0.8125rem;
  font-weight: 800;
  color: var(--text-primary);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  max-width: 100%;
  letter-spacing: -0.01em;
}

.route-connector {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 4px;
  min-width: 0;
  padding: 0 4px;
  margin-bottom: 10px; /* align with dots */
}

.connector-line {
  flex: 1;
  height: 1.5px;
  background: repeating-linear-gradient(
    90deg,
    var(--border-color) 0px,
    var(--border-color) 4px,
    transparent 4px,
    transparent 8px
  );
}

.duration-chip {
  display: inline-flex;
  align-items: center;
  gap: 2px;
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 99px;
  padding: 2px 6px;
  font-size: 0.5625rem;
  font-weight: 700;
  color: var(--text-secondary);
  white-space: nowrap;
  flex-shrink: 0;
}

/* ── VEHICLE ── */
.vehicle-chip {
  display: inline-flex;
  align-items: center;
  gap: 0.3rem;
  font-size: 0.75rem;
  font-weight: 600;
  color: var(--text-secondary);
}

/* ── FOOTER ── */
.card-footer {
  margin-top: auto;
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 0.75rem;
  border-top: 1px solid var(--border-color);
}

.price-block { display: flex; flex-direction: column; }
.price-label {
  font-size: 0.625rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-secondary);
}
.price-val {
  font-size: 1.375rem;
  font-weight: 900;
  color: var(--accent-text);
  letter-spacing: -0.02em;
  line-height: 1.1;
}

.cta-circle {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  background: var(--bg-secondary);
  border: 1.5px solid var(--border-color);
  color: var(--text-primary);
  display: flex;
  align-items: center;
  justify-content: center;
  transition: background-color 200ms ease, color 200ms ease, border-color 200ms ease, transform 250ms var(--ease-out);
  flex-shrink: 0;
}

/* ── STATES ── */
.state-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 4rem 2rem;
  gap: 1rem;
  text-align: center;
}
.state-icon { font-size: 3rem; }
.state-icon--error { color: #ef4444; }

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
  font-family: inherit;
}
.retry-btn:active { transform: scale(0.97); }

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
.empty-icon { font-size: 3.5rem; opacity: 0.4; }
.empty-title { font-size: 1rem; font-weight: 600; margin: 0; }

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
  transition: border-color 0.18s ease;
  min-height: 44px;
  font-family: inherit;
}
.clear-filters-btn:hover { border-color: var(--accent-text); }

@media (prefers-reduced-motion: reduce) {
  .shuttle-card, .card-img, .cta-circle, .retry-btn, .clear-filters-btn {
    transition: none;
    animation: none;
  }
}
</style>
