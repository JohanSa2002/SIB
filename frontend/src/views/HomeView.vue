<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { useAuthStore } from '@/stores/auth'
import { businessService } from '@/services/businessService'
import { shuttlesService } from '@/services/shuttlesService'
import { analyticsService } from '@/services/analyticsService'
import DelayedVideoMedia from '@/components/DelayedVideoMedia.vue'
import type { Business, Shuttle } from '@/types'

const router = useRouter()
const { t } = useI18n()
const authStore = useAuthStore()

const activities = ref<Business[]>([])
const trips = ref<Shuttle[]>([])
const loadingActivities = ref(true)
const loadingTrips = ref(true)

const firstName = computed(() => {
  const name = authStore.userName as string | undefined
  return name ? name.split(' ')[0] : ''
})

async function loadActivities() {
  try {
    const all = await businessService.getActivities()
    activities.value = all.filter(a => a.is_featured).slice(0, 10)
  } catch (e) {
    console.error('SIBU | Error cargando actividades destacadas', e)
  } finally {
    loadingActivities.value = false
  }
}

async function loadTrips() {
  try {
    const all = await shuttlesService.getAllShuttles({ is_active: true })
    trips.value = [...all]
      .sort((a, b) => (b.created_at || '').localeCompare(a.created_at || ''))
      .slice(0, 10)
  } catch (e) {
    console.error('SIBU | Error cargando viajes destacados', e)
  } finally {
    loadingTrips.value = false
  }
}

function goToMap() {
  analyticsService.logEvent({ event_name: 'home_cta_click', properties: { target: 'map' } })
  router.push({ name: 'map' })
}

function goToSchedules() {
  analyticsService.logEvent({ event_name: 'home_cta_click', properties: { target: 'schedules' } })
  router.push({ name: 'schedules' })
}

function goToDiscover() {
  router.push({ name: 'discover' })
}

function goToTuristicos() {
  analyticsService.logEvent({ event_name: 'home_cta_click', properties: { target: 'viajes_turisticos' } })
  router.push({ name: 'ViajesTuristicos' })
}

function goToTaxis() {
  analyticsService.logEvent({ event_name: 'home_cta_click', properties: { target: 'taxis_locales' } })
  router.push({ name: 'TaxisLocales' })
}

function openActivity(biz: Business) {
  analyticsService.logEvent({ event_name: 'view_details', entity_type: 'business', entity_id: biz.id, entity_name: biz.name })
  router.push('/business/' + biz.id)
}

function openTrip(shuttle: Shuttle) {
  analyticsService.logEvent({ event_name: 'view_details', entity_type: 'shuttle', entity_id: shuttle.id, entity_name: shuttle.route_name })
  router.push({ name: 'ShuttleDetalle', params: { id: shuttle.id } })
}

onMounted(() => {
  analyticsService.logEvent({ event_name: 'screen_view', properties: { screen_name: 'Home' } })
  loadActivities()
  loadTrips()
})
</script>

<template>
  <div class="home-view">
    <!-- Hero / Greeting -->
    <section class="hero">
      <p class="hero-eyebrow">{{ t('home.eyebrow') }}</p>
      <h1 class="hero-title">
        {{ firstName ? t('home.greetingNamed', { name: firstName }) : t('home.greeting') }}
      </h1>
      <p class="hero-subtitle">{{ t('home.subtitle') }}</p>

      <div class="hero-actions">
        <button class="hero-cta hero-cta--primary" @click="goToMap">
          <span class="material-icons notranslate" translate="no">directions_bus</span>
          <span>{{ t('home.ctaLiveBus') }}</span>
        </button>
        <button class="hero-cta hero-cta--secondary" @click="goToSchedules">
          <span class="material-icons notranslate" translate="no">schedule</span>
          <span>{{ t('home.ctaSchedules') }}</span>
        </button>
      </div>
    </section>

    <!-- Actividades destacadas -->
    <section class="home-section">
      <div class="section-head">
        <h2 class="section-title">{{ t('home.activitiesTitle') }}</h2>
        <p class="section-subtitle">{{ t('home.activitiesSubtitle') }}</p>
      </div>

      <div v-if="loadingActivities" class="carousel-row" aria-busy="true">
        <div v-for="n in 3" :key="n" class="feature-card feature-card--skeleton"></div>
      </div>

      <div v-else-if="activities.length > 0" class="carousel-row">
        <button
          v-for="(biz, idx) in activities"
          :key="biz.id"
          class="feature-card"
          :style="{ '--i': idx % 8 }"
          @click="openActivity(biz)"
        >
          <div class="feature-card__media">
            <DelayedVideoMedia
              :videoUrl="biz.video_url"
              :imageUrl="biz.image_url"
              type="business"
              :alt="biz.name"
              imgClass="feature-card__img"
            />
          </div>
          <div class="feature-card__body">
            <p class="feature-card__name">{{ biz.name }}</p>
            <p v-if="biz.area" class="feature-card__meta">
              <span class="material-icons notranslate" translate="no">location_on</span>
              {{ biz.area }}
            </p>
          </div>
        </button>
      </div>

      <p v-else class="empty-hint">{{ t('home.noActivities') }}</p>

      <button class="section-more-btn" @click="goToDiscover">
        {{ t('home.moreActivities') }}
        <span class="material-icons notranslate" translate="no">arrow_forward</span>
      </button>
    </section>

    <!-- Viajes personalizados -->
    <section class="home-section">
      <div class="section-head">
        <h2 class="section-title">{{ t('home.tripsTitle') }}</h2>
        <p class="section-subtitle">{{ t('home.tripsSubtitle') }}</p>
      </div>

      <div v-if="loadingTrips" class="carousel-row" aria-busy="true">
        <div v-for="n in 3" :key="n" class="feature-card feature-card--skeleton"></div>
      </div>

      <div v-else-if="trips.length > 0" class="carousel-row">
        <button
          v-for="(shuttle, idx) in trips"
          :key="shuttle.id"
          class="feature-card"
          :style="{ '--i': idx % 8 }"
          @click="openTrip(shuttle)"
        >
          <div class="feature-card__media">
            <DelayedVideoMedia
              :videoUrl="shuttle.video_url"
              :imageUrl="shuttle.image_url"
              type="shuttle"
              :alt="shuttle.route_name"
              imgClass="feature-card__img"
            />
          </div>
          <div class="feature-card__body">
            <p class="feature-card__name">{{ shuttle.origin }} → {{ shuttle.destination }}</p>
            <p v-if="shuttle.price_per_person" class="feature-card__meta">
              <span class="material-icons notranslate" translate="no">payments</span>
              {{ t('home.from') }} ${{ shuttle.price_per_person }}
            </p>
          </div>
        </button>
      </div>

      <p v-else class="empty-hint">{{ t('home.noTrips') }}</p>

      <div class="trips-actions">
        <button class="trips-btn" @click="goToTuristicos">
          <span class="material-icons notranslate" translate="no">card_travel</span>
          {{ t('home.ctaTuristicos') }}
        </button>
        <button class="trips-btn trips-btn--outline" @click="goToTaxis">
          <span class="material-icons notranslate" translate="no">local_taxi</span>
          {{ t('home.ctaTaxis') }}
        </button>
      </div>
    </section>
  </div>
</template>

<style scoped>
.home-view {
  padding: 24px 20px calc(32px + var(--safe-area-bottom));
  display: flex;
  flex-direction: column;
  gap: 36px;
  max-width: 720px;
  margin: 0 auto;
  width: 100%;
}

/* ── HERO ── */
.hero {
  display: flex;
  flex-direction: column;
}

.hero-eyebrow {
  font-size: 0.8rem;
  font-weight: 800;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--active-color);
  margin: 0 0 6px;
}

.hero-title {
  font-size: 1.6rem;
  font-weight: 900;
  color: var(--text-primary);
  margin: 0 0 6px;
  letter-spacing: -0.01em;
}

.hero-subtitle {
  font-size: 0.95rem;
  color: var(--text-secondary);
  margin: 0 0 20px;
}

.hero-actions {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
}

.hero-cta {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 20px 12px;
  border-radius: 1.25rem;
  font-weight: 800;
  font-size: 0.9rem;
  cursor: pointer;
  border: none;
  transition: transform 160ms ease-out, box-shadow 160ms ease-out;
}

.hero-cta .material-icons {
  font-size: 26px;
}

.hero-cta--primary {
  background: var(--active-color);
  color: #101820;
  box-shadow: 0 10px 24px rgba(254, 231, 21, 0.25);
}

.hero-cta--secondary {
  background: var(--card-bg);
  color: var(--text-primary);
  border: 1px solid var(--border-color);
}

.hero-cta:active {
  transform: scale(0.97);
}

@media (hover: hover) and (pointer: fine) {
  .hero-cta:hover {
    transform: translateY(-2px);
  }
}

/* ── SECTIONS ── */
.home-section {
  display: flex;
  flex-direction: column;
}

.section-head {
  margin-bottom: 14px;
}

.section-title {
  font-size: 1.15rem;
  font-weight: 800;
  color: var(--text-primary);
  margin: 0 0 2px;
}

.section-subtitle {
  font-size: 0.85rem;
  color: var(--text-secondary);
  margin: 0;
}

.carousel-row {
  display: flex;
  gap: 14px;
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  padding-bottom: 4px;
  margin-bottom: 14px;
  scrollbar-width: none;
}

.carousel-row::-webkit-scrollbar {
  display: none;
}

.feature-card {
  flex: 0 0 auto;
  width: 200px;
  scroll-snap-align: start;
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 1.125rem;
  overflow: hidden;
  cursor: pointer;
  text-align: left;
  padding: 0;
  font-family: inherit;
  display: flex;
  flex-direction: column;
  transition: transform 160ms ease-out, box-shadow 160ms ease-out;
  animation: feature-card-enter 300ms ease-out both;
  animation-delay: calc(var(--i, 0) * 60ms);
}

.feature-card:active {
  transform: scale(0.97);
}

@media (hover: hover) and (pointer: fine) {
  .feature-card:hover {
    transform: translateY(-4px);
    box-shadow: 0 10px 24px rgba(0, 0, 0, 0.12);
  }
}

.feature-card__media {
  position: relative;
  width: 100%;
  height: 120px;
  background: var(--bg-secondary);
}

.feature-card__body {
  padding: 10px 12px 12px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.feature-card__name {
  font-size: 0.85rem;
  font-weight: 700;
  color: var(--text-primary);
  margin: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.feature-card__meta {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 0.72rem;
  color: var(--text-secondary);
  margin: 0;
}

.feature-card__meta .material-icons {
  font-size: 13px;
}

.feature-card--skeleton {
  height: 178px;
  background: linear-gradient(90deg, var(--bg-secondary) 25%, var(--border-color) 50%, var(--bg-secondary) 75%);
  background-size: 800px 100%;
  animation: shimmer 1.4s infinite linear;
  cursor: default;
}

@keyframes shimmer {
  0% { background-position: -400px 0; }
  100% { background-position: 400px 0; }
}

@keyframes feature-card-enter {
  from { opacity: 0; transform: translateY(12px); }
  to { opacity: 1; transform: translateY(0); }
}

.empty-hint {
  font-size: 0.85rem;
  color: var(--text-secondary);
  padding: 20px 0;
  text-align: center;
  margin: 0 0 14px;
}

.section-more-btn {
  align-self: flex-start;
  display: flex;
  align-items: center;
  gap: 6px;
  background: transparent;
  border: none;
  color: var(--active-color);
  font-weight: 700;
  font-size: 0.88rem;
  cursor: pointer;
  padding: 4px 0;
  transition: transform 150ms ease-out;
}

.section-more-btn .material-icons {
  font-size: 18px;
  transition: transform 150ms ease-out;
}

.section-more-btn:active {
  transform: scale(0.97);
}

@media (hover: hover) and (pointer: fine) {
  .section-more-btn:hover .material-icons {
    transform: translateX(3px);
  }
}

.trips-actions {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
}

.trips-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 14px 12px;
  border-radius: 1rem;
  font-weight: 800;
  font-size: 0.85rem;
  cursor: pointer;
  border: none;
  background: var(--active-color);
  color: #101820;
  transition: transform 160ms ease-out;
}

.trips-btn--outline {
  background: transparent;
  color: var(--text-primary);
  border: 1px solid var(--border-color);
}

.trips-btn:active {
  transform: scale(0.97);
}

@media (hover: hover) and (pointer: fine) {
  .trips-btn:hover {
    transform: translateY(-2px);
  }
}

@media (prefers-reduced-motion: reduce) {
  .feature-card {
    animation: none;
    opacity: 1;
    transform: none;
  }

  .feature-card--skeleton {
    animation: none;
    background: var(--bg-secondary);
  }

  .hero-cta:hover,
  .feature-card:hover,
  .trips-btn:hover {
    transform: none;
  }
}
</style>
