<script setup lang="ts">
import { ref, onMounted, onUnmounted, computed, watch } from 'vue'
import { businessService } from '@/services/businessService'
import type { Business } from '@/types'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { analyticsService } from '@/services/analyticsService'
import AuthGuard from '@/components/common/AuthGuard.vue'
import DelayedVideoMedia from '@/components/DelayedVideoMedia.vue'

const router = useRouter()
const { t, locale } = useI18n()

function bizName(b: Business) {
  return (locale.value === 'en' && b.name_en) ? b.name_en : b.name
}
const businesses       = ref<Business[]>([])
const isLoading        = ref(false)
const error            = ref<string | null>(null)
const searchQuery      = ref('')
const selectedCategory = ref('Todas')
const selectedDate     = ref('Todas')

// Infinite Scroll
const displayLimit   = ref(12)
const observerTarget = ref<HTMLElement | null>(null)
let observer: IntersectionObserver | null = null

// Carousel
const carouselIndex = ref(0)
let carouselTimer: ReturnType<typeof setInterval> | null = null
let touchStartX = 0

// ── Categorías con emoji
const CATEGORY_META: Record<string, { emoji: string; key: string }> = {
  'Todas':              { emoji: '⭐', key: 'discover.categories.all' },
  'Turismo':            { emoji: '🌄', key: 'discover.categories.tourism' },
  'Actividades de Hoy': { emoji: '📅', key: 'discover.categories.today' },
  'Aventura':           { emoji: '🏕️', key: 'discover.categories.adventure' },
  'Gastronomía':        { emoji: '🍽️', key: 'discover.categories.gastronomy' },
  'Cultura':            { emoji: '🎭', key: 'discover.categories.culture' },
  'Bienestar':          { emoji: '🧘', key: 'discover.categories.wellness' },
  'Naturaleza':         { emoji: '🌿', key: 'discover.categories.nature' },
}

// ── Color de acento por categoría (mismo sistema que BusinessDetailsView)
const CAT_ACCENT: Record<string, string> = {
  'Turismo':            '#38bdf8',
  'Aventura':           '#fb923c',
  'Gastronomía':        '#fb7185',
  'Cultura':            '#c084fc',
  'Bienestar':          '#34d399',
  'Naturaleza':         '#4ade80',
  'Actividades de Hoy': '#fcd34d',
  'Restaurante':        '#f97316',
  'Hotel':              '#60a5fa',
  'Café':               '#d97706',
  'Comercio':           '#a3e635',
  'Bebidas':            '#818cf8',
}

// Light accent colors need dark text
const CAT_ACCENT_LIGHT = new Set(['#fee715', '#fcd34d', '#4ade80', '#a3e635'])

function catAccentColor(cat?: string | null): string {
  return CAT_ACCENT[cat ?? ''] ?? '#fee715'
}

function catAccentTextColor(cat?: string | null): string {
  return CAT_ACCENT_LIGHT.has(catAccentColor(cat)) ? '#101820' : '#fff'
}

// ── Opciones de fecha
const DATE_OPTIONS = computed(() => [
  { value: 'Hoy',    label: t('discover.dateFilter.today') },
  { value: 'Semana', label: t('discover.dateFilter.week') },
  { value: 'Todas',  label: t('discover.dateFilter.all') },
])

function catName(cat: string) {
  const meta = CATEGORY_META[cat]
  return meta ? t(meta.key) : cat
}

function catEmoji(cat: string) {
  return CATEGORY_META[cat]?.emoji ?? '📍'
}

function selectCategory(cat: string) {
  selectedCategory.value = cat
}

function selectDate(val: string) {
  selectedDate.value = val
}

// ── Carousel
function advanceCarousel() {
  if (featuredBusinesses.value.length > 1) {
    carouselIndex.value = (carouselIndex.value + 1) % featuredBusinesses.value.length
  }
}

function goToSlide(i: number) {
  carouselIndex.value = i
  resetCarouselTimer()
}

function resetCarouselTimer() {
  if (carouselTimer) clearInterval(carouselTimer)
  carouselTimer = setInterval(advanceCarousel, 4000)
}

function onCarouselTouchStart(e: TouchEvent) {
  touchStartX = e.touches[0]?.clientX ?? 0
  if (carouselTimer) clearInterval(carouselTimer)
}

function onCarouselTouchEnd(e: TouchEvent) {
  const dx = (e.changedTouches[0]?.clientX ?? touchStartX) - touchStartX
  if (Math.abs(dx) > 50) {
    const total = featuredBusinesses.value.length
    carouselIndex.value = dx < 0
      ? (carouselIndex.value + 1) % total
      : (carouselIndex.value - 1 + total) % total
  }
  resetCarouselTimer()
}

// ── Urgency badges
function getActivityUrgency(b: Business): { type: 'today' | 'soon' | 'new'; label: string } | null {
  const now      = new Date()
  const todayStr = now.toLocaleDateString('sv-SE')
  const todayDay = now.getDay()

  if (b.activity_type === 'weekly') {
    if (b.recurrence_day === todayDay) return { type: 'today', label: 'HOY' }
    return null
  }

  if (!b.start_date) return null

  const end = b.end_date ?? b.start_date
  if (b.start_date <= todayStr && end >= todayStr) return { type: 'today', label: 'HOY' }

  if (b.start_date > todayStr) {
    const startMs   = new Date(b.start_date + 'T00:00:00').getTime()
    const todayMs   = new Date(todayStr    + 'T00:00:00').getTime()
    const daysUntil = Math.round((startMs - todayMs) / 86400000)
    if (daysUntil <= 7) return { type: 'soon', label: `${daysUntil}d` }
  }

  const createdAt = (b as any).created_at
  if (createdAt) {
    const daysSince = Math.round((Date.now() - new Date(createdAt).getTime()) / 86400000)
    if (daysSince <= 7) return { type: 'new', label: 'NUEVO' }
  }

  return null
}

async function loadBusinesses(silent = false) {
  if (!silent || businesses.value.length === 0) isLoading.value = true
  error.value = null
  try {
    businesses.value = await businessService.getActivities()
  } catch (e) {
    console.error('Error loading businesses:', e)
    if (businesses.value.length === 0) error.value = t('discover.error')
  } finally {
    isLoading.value = false
  }
}

function handleRefocus() { loadBusinesses(true) }

onMounted(() => {
  analyticsService.logEvent({ event_name: 'screen_view', screen_name: 'Discover' })
  loadBusinesses()
  window.addEventListener('app-refocus', handleRefocus)
  resetCarouselTimer()

  observer = new IntersectionObserver((entries) => {
    if (entries[0]?.isIntersecting) displayLimit.value += 12
  }, { rootMargin: '400px' })

  if (observerTarget.value && observer) observer.observe(observerTarget.value)
})

onUnmounted(() => {
  window.removeEventListener('app-refocus', handleRefocus)
  if (observer) observer.disconnect()
  if (carouselTimer) clearInterval(carouselTimer)
})

watch([selectedCategory, selectedDate, searchQuery], () => { displayLimit.value = 12 })
watch(() => featuredBusinesses.value.length, () => { carouselIndex.value = 0 })

// ── Computados
const categories = computed<string[]>(() => {
  const cats = new Set(
    businesses.value
      .map(b => b.category || '')
      .filter(c => c && c !== 'Actividades de Hoy')
  )
  return ['Todas', ...Array.from(cats)]
})

const DAYS_ES = ['Domingo', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado']

function matchesDate(b: Business): boolean {
  if (selectedDate.value === 'Todas') return true
  const now      = new Date()
  const todayStr = now.toLocaleDateString('sv-SE')
  const todayDay = now.getDay()
  const notExpired = !b.end_date || b.end_date >= todayStr

  if (b.activity_type === 'weekly') {
    if (!notExpired) return false
    if (selectedDate.value === 'Hoy')    return b.recurrence_day === todayDay
    if (selectedDate.value === 'Semana') return true
    return true
  }

  const actStart = b.start_date ?? null
  const actEnd   = b.end_date   ?? actStart

  if (selectedDate.value === 'Hoy') {
    if (!actStart) return false
    return actStart <= todayStr && (actEnd ?? todayStr) >= todayStr
  }
  if (selectedDate.value === 'Semana') {
    if (!actStart) return false
    const weekEnd = new Date(now)
    weekEnd.setDate(now.getDate() + 7)
    const weekEndStr = weekEnd.toISOString().slice(0, 10)
    return actStart <= weekEndStr && (actEnd ?? actStart) >= todayStr
  }
  return true
}

function formatActivityDate(b: Business): string {
  const fmt = (d: string) => { const [, m, day] = d.split('-'); return `${day}/${m}` }
  if (b.activity_type === 'weekly') {
    if (b.recurrence_day == null) return ''
    return `Todos los ${DAYS_ES[b.recurrence_day]}`
  }
  if (!b.start_date) return ''
  if (!b.end_date || b.end_date === b.start_date) return fmt(b.start_date)
  return `${fmt(b.start_date)} – ${fmt(b.end_date!)}`
}

function formatTime(t: string): string {
  const [h = '0', m = '0'] = t.split(':')
  const hour = parseInt(h)
  const ampm = hour >= 12 ? 'pm' : 'am'
  const h12  = hour % 12 || 12
  return `${h12}:${m}${ampm}`
}

function formatActivityTime(b: Business): string {
  if (!b.start_time) return ''
  const start = formatTime(b.start_time)
  if (!b.end_time) return start
  return `${start} – ${formatTime(b.end_time)}`
}

const filteredBusinesses = computed(() => {
  let list = businesses.value
  if (selectedCategory.value !== 'Todas')
    list = list.filter(b => b.category === selectedCategory.value)
  if (selectedDate.value !== 'Todas')
    list = list.filter(matchesDate)
  if (searchQuery.value.trim())
    list = list.filter(b =>
      b.name.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      (b.area && b.area.toLowerCase().includes(searchQuery.value.toLowerCase())) ||
      (b.category && b.category.toLowerCase().includes(searchQuery.value.toLowerCase()))
    )
  return list
})

const featuredBusinesses = computed(() =>
  businesses.value.filter(b => b.is_featured).slice(0, 6)
)

const gridBusinesses = computed(() => {
  const hasFilter = selectedCategory.value !== 'Todas' || selectedDate.value !== 'Todas' || searchQuery.value.trim()
  if (hasFilter) return filteredBusinesses.value.slice(0, displayLimit.value)
  return businesses.value.slice(3, Math.max(3, displayLimit.value + 3))
})

const isFiltering = computed(() =>
  selectedCategory.value !== 'Todas' || selectedDate.value !== 'Todas' || searchQuery.value.trim() !== ''
)

function handleExplore(biz: Business) {
  analyticsService.logEvent({
    event_name: 'view_details',
    entity_type: 'business',
    entity_id: biz.id,
    entity_name: biz.name
  })
  router.push('/business/' + biz.id)
}

function resetFilters() {
  selectedCategory.value = 'Todas'
  selectedDate.value = 'Todas'
  searchQuery.value = ''
}
</script>

<template>
  <div class="disc-page">

    <!-- ── HEADER ── -->
    <header class="disc-header">
      <div class="header-body">
        <h1 class="disc-title">{{ t('discover.title') }}</h1>
        <p class="disc-sub">{{ t('discover.subtitle') }}</p>
      </div>

      <div class="search-wrap">
        <span class="material-icons search-icon notranslate" translate="no">search</span>
        <input
          v-model="searchQuery"
          type="text"
          class="search-input"
          :placeholder="t('discover.searchPlaceholder')"
        />
        <button v-if="searchQuery" class="search-clear" @click="searchQuery = ''">
          <span class="material-icons notranslate" translate="no">close</span>
        </button>
      </div>
    </header>

    <!-- ── FILTER PILLS BAR ── -->
    <div class="filter-bar">
      <!-- Category pills — horizontal scroll -->
      <div class="pills-row">
        <button
          v-for="cat in categories"
          :key="cat"
          class="pill"
          :class="{ 'pill--active': selectedCategory === cat }"
          @click="selectCategory(cat)"
        >
          <span class="pill__emoji">{{ catEmoji(cat) }}</span>
          <span>{{ catName(cat) }}</span>
        </button>
      </div>

      <!-- Date pills -->
      <div class="date-pills-row">
        <button
          v-for="opt in DATE_OPTIONS"
          :key="opt.value"
          class="date-pill"
          :class="{ 'date-pill--active': selectedDate === opt.value }"
          @click="selectDate(opt.value)"
        >
          {{ opt.label }}
        </button>
      </div>
    </div>

    <!-- ── SKELETON LOADING ── -->
    <div v-if="isLoading" class="skel-wrap">
      <div class="skel-section-label shimmer"></div>
      <div class="skel-feat-row">
        <div v-for="n in 3" :key="n" class="skel-feat shimmer"></div>
      </div>
      <div class="skel-section-label skel-section-label--sm shimmer"></div>
      <div class="skel-grid">
        <div v-for="n in 6" :key="n" class="skel-card">
          <div class="skel-img shimmer"></div>
          <div class="skel-info">
            <div class="skel-line shimmer"></div>
            <div class="skel-line skel-line--sm shimmer"></div>
          </div>
        </div>
      </div>
    </div>

    <!-- ── ERROR ── -->
    <div v-else-if="error" class="state-center">
      <span class="material-icons error-icon notranslate" translate="no">error_outline</span>
      <p class="error-text">{{ error }}</p>
      <button class="cta-btn" @click="loadBusinesses()">
        <span class="material-icons notranslate" translate="no">refresh</span>
        {{ t('common.retry') }}
      </button>
    </div>

    <!-- ── CONTENT ── -->
    <template v-else>
      <div class="disc-content">

        <!-- Filter results view -->
        <div v-if="isFiltering">
          <div class="results-bar">
            <span class="results-count">
              {{ t('discover.results', { count: filteredBusinesses.length }) }}
            </span>
            <button class="reset-btn" @click="resetFilters">
              <span class="material-icons notranslate" translate="no">refresh</span>
              {{ t('common.clear') }}
            </button>
          </div>

          <AuthGuard
            :title="t('discover.auth.title')"
            :message="t('discover.auth.message')"
          >
            <TransitionGroup name="fade" tag="div" class="biz-grid" v-if="filteredBusinesses.length > 0">
              <div
                v-for="(biz, idx) in gridBusinesses"
                :key="biz.id"
                class="biz-card"
                :style="{ '--i': idx % 12, '--cat-accent': catAccentColor(biz.category) }"
                @click="handleExplore(biz)"
              >
                <div class="biz-card__img-wrap">
                  <DelayedVideoMedia
                    :videoUrl="biz.video_url"
                    :imageUrl="biz.image_url"
                    type="business"
                    :alt="biz.name"
                    imgClass="biz-card__img"
                  />
                  <span class="biz-card__cat-badge">{{ catEmoji(biz.category || '') }}</span>
                  <span
                    v-if="getActivityUrgency(biz)"
                    class="biz-card__urgency"
                    :class="`biz-card__urgency--${getActivityUrgency(biz)!.type}`"
                  >{{ getActivityUrgency(biz)!.label }}</span>
                </div>
                <div class="biz-card__info">
                  <p class="biz-card__name">{{ bizName(biz) }}</p>
                  <p v-if="biz.start_date || biz.activity_type === 'weekly'" class="biz-card__area">
                    <span class="material-icons notranslate" translate="no">event</span>
                    {{ formatActivityDate(biz) }}
                  </p>
                  <p v-if="formatActivityTime(biz)" class="biz-card__area">
                    <span class="material-icons notranslate" translate="no">schedule</span>
                    {{ formatActivityTime(biz) }}
                  </p>
                  <p v-if="biz.area" class="biz-card__area">
                    <span class="material-icons notranslate" translate="no">location_on</span>
                    {{ biz.area }}
                  </p>
                </div>
              </div>
            </TransitionGroup>

            <div ref="observerTarget" class="observer-anchor"></div>

            <div v-if="filteredBusinesses.length === 0" class="empty-state">
              <span class="material-icons empty-icon notranslate" translate="no">search_off</span>
              <h2 class="empty-title">{{ t('discover.noResults') }}</h2>
              <p class="empty-sub">{{ t('discover.noResultsDesc') }}</p>
            </div>
          </AuthGuard>
        </div>

        <!-- Default view (featured + all) -->
        <div v-else>
          <AuthGuard
            :title="t('discover.auth.title')"
            :message="t('discover.auth.message')"
          >
            <!-- ── FEATURED CAROUSEL (swipeable) ── -->
            <div v-if="featuredBusinesses.length > 0" class="featured-section">
              <p class="section-label">{{ t('discover.sections.featured') }}</p>

              <div
                class="feat-carousel"
                @touchstart="onCarouselTouchStart"
                @touchend="onCarouselTouchEnd"
              >
                <div
                  class="feat-track"
                  :style="{ transform: `translateX(-${carouselIndex * 100}%)` }"
                >
                  <div
                    v-for="biz in featuredBusinesses"
                    :key="biz.id"
                    class="feat-card"
                    :style="{ '--cat-accent': catAccentColor(biz.category) }"
                    @click="handleExplore(biz)"
                  >
                    <DelayedVideoMedia
                      :videoUrl="biz.video_url"
                      :imageUrl="biz.image_url"
                      type="business"
                      :alt="biz.name"
                      imgClass="feat-card__img"
                    />
                    <div class="feat-card__premium-tag">
                      <span class="material-icons notranslate" translate="no" style="font-size: 0.8rem;">workspace_premium</span>
                      {{ t('common.premium') }}
                    </div>
                    <div class="feat-card__overlay">
                      <span class="feat-card__badge" :style="{ background: catAccentColor(biz.category), color: catAccentTextColor(biz.category) }">
                        {{ catEmoji(biz.category || '') }} {{ catName(biz.category || '') }}
                      </span>
                      <p class="feat-card__name">{{ bizName(biz) }}</p>
                      <p v-if="formatActivityTime(biz)" class="feat-card__area">
                        <span class="material-icons notranslate" translate="no">schedule</span>
                        {{ formatActivityTime(biz) }}
                      </p>
                      <p v-if="biz.area" class="feat-card__area">
                        <span class="material-icons notranslate" translate="no">location_on</span>
                        {{ biz.area }}
                      </p>
                    </div>
                  </div>
                </div>

                <!-- Dot indicators -->
                <div v-if="featuredBusinesses.length > 1" class="carousel-dots">
                  <button
                    v-for="(_, i) in featuredBusinesses"
                    :key="i"
                    class="carousel-dot"
                    :class="{ 'carousel-dot--active': i === carouselIndex }"
                    @click.stop="goToSlide(i)"
                  />
                </div>
              </div>
            </div>

            <!-- ── ALL PLACES GRID ── -->
            <div v-if="gridBusinesses.length > 0" class="all-section">
              <p class="section-label">{{ t('discover.sections.allPlaces') }}</p>
              <TransitionGroup name="fade" tag="div" class="biz-grid">
                <div
                  v-for="(biz, idx) in gridBusinesses"
                  :key="biz.id"
                  class="biz-card"
                  :style="{ '--i': idx % 12, '--cat-accent': catAccentColor(biz.category) }"
                  @click="handleExplore(biz)"
                >
                  <div class="biz-card__img-wrap">
                    <DelayedVideoMedia
                      :videoUrl="biz.video_url"
                      :imageUrl="biz.image_url"
                      type="business"
                      :alt="biz.name"
                      imgClass="biz-card__img"
                    />
                    <span class="biz-card__cat-badge">{{ catEmoji(biz.category || '') }}</span>
                    <span
                      v-if="getActivityUrgency(biz)"
                      class="biz-card__urgency"
                      :class="`biz-card__urgency--${getActivityUrgency(biz)!.type}`"
                    >{{ getActivityUrgency(biz)!.label }}</span>
                  </div>
                  <div class="biz-card__info">
                    <p class="biz-card__name">{{ bizName(biz) }}</p>
                    <p v-if="biz.start_date || biz.activity_type === 'weekly'" class="biz-card__area">
                      <span class="material-icons notranslate" translate="no">event</span>
                      {{ formatActivityDate(biz) }}
                    </p>
                    <p v-if="formatActivityTime(biz)" class="biz-card__area">
                      <span class="material-icons notranslate" translate="no">schedule</span>
                      {{ formatActivityTime(biz) }}
                    </p>
                    <p v-if="biz.area" class="biz-card__area">
                      <span class="material-icons notranslate" translate="no">location_on</span>
                      {{ biz.area }}
                    </p>
                  </div>
                </div>
              </TransitionGroup>

              <div ref="observerTarget" class="observer-anchor"></div>
            </div>

            <div v-if="businesses.length === 0" class="empty-state">
              <span class="material-icons empty-icon notranslate" translate="no">storefront</span>
              <h2 class="empty-title">{{ t('discover.empty') }}</h2>
              <p class="empty-sub">{{ t('discover.emptyDesc') }}</p>
            </div>
          </AuthGuard>
        </div>

      </div>
    </template>
  </div>
</template>

<style scoped>
/* ─────────────────────────────
   PAGE
───────────────────────────── */
.disc-page {
  min-height: 100vh;
  background: var(--bg-primary);
  padding-bottom: 100px;
}

/* ─────────────────────────────
   HEADER
───────────────────────────── */
.disc-header {
  padding: 1.25rem 1.25rem 1rem;
  background: var(--bg-secondary);
  display: flex;
  flex-direction: column;
  gap: 0.875rem;
}

.header-body { display: flex; flex-direction: column; gap: 0.125rem; }

.disc-title {
  font-size: 1.45rem;
  font-weight: 900;
  color: var(--text-primary);
  margin: 0;
  letter-spacing: -0.03em;
}

.disc-sub {
  margin: 0;
  font-size: 0.8125rem;
  color: var(--text-secondary);
  font-weight: 500;
}

/* Search */
.search-wrap {
  display: flex;
  align-items: center;
  gap: 0.625rem;
  background: var(--bg-primary);
  border: 1.5px solid var(--border-color);
  border-radius: 0.875rem;
  padding: 0.75rem 1rem;
  transition: border-color 0.2s;
}
.search-wrap:focus-within { border-color: var(--accent-text); }
.search-icon { font-size: 1.25rem; color: var(--accent-text); flex-shrink: 0; }
.search-input {
  flex: 1;
  border: none;
  background: transparent;
  font-size: 0.9375rem;
  color: var(--text-primary);
  outline: none;
  font-family: inherit;
}
.search-clear {
  background: none;
  border: none;
  color: var(--text-secondary);
  cursor: pointer;
  display: flex;
  align-items: center;
  padding: 0;
  flex-shrink: 0;
}

/* ─────────────────────────────
   FILTER PILLS BAR
───────────────────────────── */
.filter-bar {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border-color);
  padding: 0.625rem 0 0;
  position: sticky;
  top: 0;
  z-index: 100;
  display: flex;
  flex-direction: column;
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
}

/* Category pills row */
.pills-row {
  display: flex;
  gap: 0.5rem;
  padding: 0 1.25rem 0.5rem;
  overflow-x: auto;
  scrollbar-width: none;
  -ms-overflow-style: none;
}
.pills-row::-webkit-scrollbar { display: none; }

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
.pill:active { transform: scale(0.92); }
.pill--active {
  background: var(--active-bg);
  border-color: var(--accent-text);
  color: var(--accent-text);
}
.pill__emoji { font-size: 0.9375rem; line-height: 1; }

/* Date pills row */
.date-pills-row {
  display: flex;
  gap: 0.25rem;
  padding: 0 1.25rem 0.5rem;
  overflow-x: auto;
  scrollbar-width: none;
  -ms-overflow-style: none;
  border-top: 1px solid var(--border-color);
  padding-top: 0.5rem;
}
.date-pills-row::-webkit-scrollbar { display: none; }

.date-pill {
  flex-shrink: 0;
  padding: 0.3rem 0.875rem;
  background: none;
  border: 1.5px solid transparent;
  border-radius: 99px;
  font-size: 0.75rem;
  font-weight: 700;
  color: var(--text-secondary);
  cursor: pointer;
  font-family: inherit;
  transition: background 0.15s, color 0.15s, border-color 0.15s, transform 0.1s;
}
.date-pill:active { transform: scale(0.92); }
.date-pill--active {
  background: var(--active-bg);
  border-color: var(--accent-text);
  color: var(--accent-text);
}

/* ─────────────────────────────
   SKELETON
───────────────────────────── */
@keyframes shimmer {
  0%   { background-position: -400px 0; }
  100% { background-position:  400px 0; }
}

.shimmer {
  background: linear-gradient(
    90deg,
    var(--border-color) 25%,
    rgba(255,255,255,0.06) 50%,
    var(--border-color) 75%
  );
  background-size: 800px 100%;
  animation: shimmer 1.4s infinite linear;
  border-radius: 0.625rem;
}

.skel-wrap { padding: 1.25rem; display: flex; flex-direction: column; gap: 1rem; }

.skel-section-label {
  width: 120px; height: 14px; border-radius: 6px; margin-bottom: 0.25rem;
}
.skel-section-label--sm { margin-top: 0.5rem; }

.skel-feat-row { display: flex; gap: 0.875rem; overflow: hidden; }
.skel-feat { flex-shrink: 0; width: 240px; height: 148px; border-radius: 1.125rem; }

.skel-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 0.875rem; }
.skel-card { display: flex; flex-direction: column; gap: 0.5rem; }
.skel-img  { width: 100%; aspect-ratio: 4/3; border-radius: 1rem; }
.skel-info { display: flex; flex-direction: column; gap: 0.375rem; padding: 0 0.125rem; }
.skel-line { height: 12px; border-radius: 4px; }
.skel-line--sm { width: 60%; }

/* ─────────────────────────────
   CONTENT WRAPPER
───────────────────────────── */
.disc-content {
  padding: 1.125rem 1.25rem;
  display: flex;
  flex-direction: column;
  gap: 0;
  max-width: 720px;
  margin: 0 auto;
}

.section-label {
  font-size: 0.9375rem;
  font-weight: 800;
  color: var(--text-primary);
  margin: 0 0 0.75rem;
  letter-spacing: -0.01em;
}

/* ─────────────────────────────
   FEATURED CAROUSEL (swipeable)
───────────────────────────── */
.featured-section { margin-bottom: 1.75rem; }

.feat-carousel {
  position: relative;
  overflow: hidden;
  border-radius: 1.25rem;
  box-shadow: 0 8px 24px rgba(0,0,0,0.25);
  user-select: none;
  -webkit-user-select: none;
}

.feat-track {
  display: flex;
  transition: transform 0.4s cubic-bezier(0.25, 0.46, 0.45, 0.94);
  will-change: transform;
}

.feat-card {
  position: relative;
  flex-shrink: 0;
  width: 100%;
  height: 200px;
  cursor: pointer;
  background: var(--card-bg);
  overflow: hidden;
}

.feat-card__img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
  transition: transform 12s linear;
}
@media (hover: hover) and (pointer: fine) {
  .feat-carousel:hover .feat-card__img {
    transform: scale(1.08);
  }
}

.feat-card__premium-tag {
  position: absolute;
  top: 12px;
  right: 12px;
  background: #fee715;
  color: #101820;
  font-size: 0.62rem;
  font-weight: 900;
  padding: 3px 8px;
  border-radius: 6px;
  letter-spacing: 0.05em;
  z-index: 2;
  display: flex;
  align-items: center;
  gap: 3px;
  box-shadow: 0 4px 12px rgba(0,0,0,0.3);
  text-transform: uppercase;
}

.feat-card__overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(
    to top,
    rgba(0,0,0,0.85) 0%,
    rgba(0,0,0,0.3) 55%,
    transparent 100%
  );
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  padding: 0.875rem;
  gap: 0.125rem;
}

.feat-card__badge {
  display: inline-flex;
  align-self: flex-start;
  align-items: center;
  gap: 0.25rem;
  background: var(--active-color);
  color: #101820;
  font-size: 0.6875rem;
  font-weight: 800;
  border-radius: 99px;
  padding: 0.2rem 0.6rem;
  letter-spacing: 0.01em;
  margin-bottom: 0.25rem;
  max-width: 90%;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.feat-card__name {
  margin: 0;
  font-size: 1rem;
  font-weight: 800;
  color: #fff;
  line-height: 1.25;
  letter-spacing: -0.02em;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.feat-card__area {
  display: flex;
  align-items: center;
  gap: 0.15rem;
  margin: 0;
  font-size: 0.75rem;
  font-weight: 600;
  color: rgba(255,255,255,0.75);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.feat-card__area .material-icons { font-size: 0.8rem !important; }

/* Carousel dots */
.carousel-dots {
  position: absolute;
  bottom: 12px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  align-items: center;
  gap: 6px;
  z-index: 3;
}

.carousel-dot {
  width: 6px;
  height: 6px;
  border-radius: 99px;
  background: rgba(255,255,255,0.4);
  border: none;
  cursor: pointer;
  padding: 0;
  transition: width 0.3s ease, background 0.3s ease;
  flex-shrink: 0;
}
.carousel-dot--active {
  width: 22px;
  background: #fff;
  box-shadow: 0 0 6px rgba(255,255,255,0.6);
}

/* ─────────────────────────────
   ALL PLACES GRID
───────────────────────────── */
.all-section { margin-bottom: 1rem; }

.biz-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 0.875rem;
}

/* Stagger entrance animation */
@keyframes card-enter {
  from { opacity: 0; transform: translateY(10px); }
  to   { opacity: 1; transform: translateY(0); }
}

.biz-card {
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 1.125rem;
  overflow: hidden;
  cursor: pointer;
  display: flex;
  flex-direction: column;
  position: relative;
  transition: transform 0.22s ease, box-shadow 0.22s ease, border-color 0.22s ease;
  box-shadow: 0 4px 16px rgba(0,0,0,0.12);
  animation: card-enter 300ms var(--ease-out) both;
  /* Stagger corto y con tope: la tarjeta 12 no debe esperar ~600ms */
  animation-delay: calc(min(var(--i, 0), 6) * 40ms);
}

/* Category color bottom strip */
.biz-card::after {
  content: '';
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 2.5px;
  background: var(--cat-accent, var(--active-color));
  opacity: 0.45;
  border-radius: 0 0 1.125rem 1.125rem;
  transition: opacity 0.22s ease;
}

@media (hover: hover) and (pointer: fine) {
  .biz-card:hover {
    border-color: var(--cat-accent, var(--active-color));
    box-shadow: 0 8px 28px rgba(0,0,0,0.2), 0 0 0 1px var(--cat-accent, var(--active-color));
    transform: translateY(-2px);
  }
  .biz-card:hover::after { opacity: 1; }
}

.biz-card:active {
  transform: scale(0.97);
  border-color: var(--cat-accent, var(--active-color));
}

.biz-card__img-wrap {
  position: relative;
  aspect-ratio: 4/3;
  width: 100%;
  overflow: hidden;
}

.biz-card__img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
  transition: transform 0.3s ease;
}
@media (hover: hover) and (pointer: fine) {
  .biz-card:hover .biz-card__img { transform: scale(1.04); }
}

.biz-card__cat-badge {
  position: absolute;
  top: 0.5rem;
  left: 0.5rem;
  background: rgba(0,0,0,0.55);
  backdrop-filter: blur(6px);
  -webkit-backdrop-filter: blur(6px);
  border-radius: 99px;
  font-size: 0.9375rem;
  line-height: 1;
  padding: 0.25rem 0.4rem;
  border: 1px solid rgba(255,255,255,0.12);
}

/* ── Urgency badges ── */
.biz-card__urgency {
  position: absolute;
  bottom: 0.5rem;
  right: 0.5rem;
  font-size: 0.5625rem;
  font-weight: 900;
  letter-spacing: 0.08em;
  padding: 3px 7px;
  border-radius: 6px;
  line-height: 1;
  text-transform: uppercase;
}

.biz-card__urgency--today {
  background: #ef4444;
  color: #fff;
  animation: pulse-badge 2s ease-in-out infinite;
}

.biz-card__urgency--soon {
  background: #f97316;
  color: #fff;
}

.biz-card__urgency--new {
  background: var(--active-color);
  color: #101820;
}

@keyframes pulse-badge {
  0%, 100% { opacity: 1; transform: scale(1); }
  50%       { opacity: 0.75; transform: scale(0.94); }
}

.biz-card__info {
  padding: 0.625rem 0.75rem 0.75rem;
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  flex-grow: 1;
}

.biz-card__name {
  margin: 0;
  font-size: 0.875rem;
  font-weight: 800;
  color: var(--text-primary);
  line-height: 1.3;
  letter-spacing: -0.01em;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.biz-card__area {
  display: flex;
  align-items: center;
  gap: 0.125rem;
  margin: 0;
  font-size: 0.6875rem;
  font-weight: 600;
  color: var(--text-secondary);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.biz-card__area .material-icons { font-size: 0.75rem !important; }

/* ─────────────────────────────
   RESULTS BAR
───────────────────────────── */
.results-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 1rem;
}
.results-count { font-size: 0.8125rem; font-weight: 700; color: var(--text-secondary); }
.reset-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  background: none;
  border: 1.5px solid var(--border-color);
  border-radius: 99px;
  padding: 0.3rem 0.75rem;
  font-size: 0.75rem;
  font-weight: 700;
  color: var(--text-secondary);
  cursor: pointer;
  font-family: inherit;
}
.reset-btn .material-icons { font-size: 0.875rem !important; }

/* ─────────────────────────────
   STATES
───────────────────────────── */
.state-center {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 4rem 1.25rem;
  gap: 1rem;
  text-align: center;
}
.error-icon { font-size: 3.5rem; color: #ef4444; opacity: 0.8; }
.error-text { font-weight: 600; color: var(--text-secondary); margin: 0; }

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 3rem 1.25rem;
  text-align: center;
}
.empty-icon  { font-size: 3.5rem; color: var(--text-secondary); opacity: 0.25; margin-bottom: 1rem; }
.empty-title { font-size: 1.125rem; font-weight: 800; color: var(--text-primary); margin: 0 0 0.5rem; }
.empty-sub   { font-size: 0.875rem; color: var(--text-secondary); max-width: 260px; margin: 0; }

.cta-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1.5rem;
  background: var(--active-color);
  color: #101820;
  border: none;
  border-radius: 99px;
  font-size: 0.875rem;
  font-weight: 800;
  cursor: pointer;
  font-family: inherit;
}

.observer-anchor { height: 40px; width: 100%; margin-top: 0.5rem; }

/* ─────────────────────────────
   TRANSITIONS
───────────────────────────── */
.fade-enter-active { transition: opacity var(--dur-base) var(--ease-out), transform var(--dur-base) var(--ease-out); }
.fade-leave-active { transition: opacity var(--dur-fast) var(--ease-out); }
.fade-enter-from   { opacity: 0; transform: translateY(8px); }
.fade-leave-to     { opacity: 0; }

@media (prefers-reduced-motion: reduce) {
  .biz-card {
    animation: none;
    opacity: 1;
    transform: none;
  }

  .fade-enter-from {
    transform: none;
  }
}
</style>
