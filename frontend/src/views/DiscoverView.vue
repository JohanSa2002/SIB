<script setup lang="ts">
import { ref, onMounted, onUnmounted, computed, watch } from 'vue'
import { businessService } from '@/services/businessService'
import type { Business } from '@/types'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { analyticsService } from '@/services/analyticsService'
import AppImage from '@/components/AppImage.vue'
import AuthGuard from '@/components/common/AuthGuard.vue'

const router = useRouter()
const { t, locale } = useI18n()

function bizName(b: Business) {
  return (locale.value === 'en' && b.name_en) ? b.name_en : b.name
}
const businesses  = ref<Business[]>([])
const isLoading   = ref(false)
const error       = ref<string | null>(null)
const searchQuery = ref('')
const selectedCategory = ref('Todas')
const selectedDate     = ref('Hoy')
const openDropdown     = ref<'category' | 'date' | null>(null)

// Infinite Scroll
const displayLimit = ref(12)
const observerTarget = ref<HTMLElement | null>(null)
let observer: IntersectionObserver | null = null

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

// ── Opciones de fecha
const DATE_OPTIONS = computed(() => [
  { value: 'Hoy',    label: t('discover.dateFilter.today'), icon: 'today' },
  { value: 'Semana', label: t('discover.dateFilter.week'),  icon: 'date_range' },
  { value: 'Todas',  label: t('discover.dateFilter.all'),   icon: 'calendar_today' },
])

function catName(cat: string) {
  const meta = CATEGORY_META[cat]
  return meta ? t(meta.key) : cat
}

function catEmoji(cat: string) {
  return CATEGORY_META[cat]?.emoji ?? '📍'
}

const dateLabel = computed(() =>
  DATE_OPTIONS.value.find((o: { value: string; label: string; icon: string }) => o.value === selectedDate.value)?.label ?? t('discover.dateFilter.label')
)

function toggleDropdown(which: 'category' | 'date') {
  openDropdown.value = openDropdown.value === which ? null : which
}

function selectCategory(cat: string) {
  selectedCategory.value = cat
  openDropdown.value = null
}

function selectDate(val: string) {
  selectedDate.value = val
  openDropdown.value = null
}

function handleDocClick(e: MouseEvent) {
  const target = e.target as HTMLElement
  if (!target.closest('.dropdown-wrap')) {
    openDropdown.value = null
  }
}

async function loadBusinesses(silent = false) {
  if (!silent || businesses.value.length === 0) {
    isLoading.value = true
  }
  error.value = null
  try {
    businesses.value = await businessService.getActivities()
  } catch (e) {
    console.error('Error loading businesses:', e)
    if (businesses.value.length === 0) {
      error.value = t('discover.error')
    }
  } finally {
    isLoading.value = false
  }
}

function handleRefocus() {
  loadBusinesses(true)
}

onMounted(() => {
  analyticsService.logEvent({ event_name: 'screen_view', screen_name: 'Discover' })
  loadBusinesses()
  window.addEventListener('app-refocus', handleRefocus)
  document.addEventListener('click', handleDocClick, true)

  observer = new IntersectionObserver((entries) => {
    if (entries[0]?.isIntersecting) {
      displayLimit.value += 12
    }
  }, { rootMargin: '400px' })

  if (observerTarget.value && observer) {
    observer.observe(observerTarget.value)
  }
})

onUnmounted(() => {
  window.removeEventListener('app-refocus', handleRefocus)
  document.removeEventListener('click', handleDocClick, true)
  if (observer) {
    observer.disconnect()
  }
})

watch([selectedCategory, selectedDate, searchQuery], () => {
  displayLimit.value = 12
})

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

  const now = new Date()
  const todayStr = now.toLocaleDateString('sv-SE') // Local YYYY-MM-DD
  const todayDay = now.getDay()

  const notExpired = !b.end_date || b.end_date >= todayStr

  if (b.activity_type === 'weekly') {
    if (!notExpired) return false
    if (selectedDate.value === 'Hoy')    return b.recurrence_day === todayDay
    if (selectedDate.value === 'Semana') return true // shows every week, still active
    return true
  }

  // 'once' (default)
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
  const [h, m] = t.split(':')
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
  businesses.value.filter(b => b.is_featured).slice(0, 4)
)

const gridBusinesses = computed(() => {
  const hasFilter = selectedCategory.value !== 'Todas' || selectedDate.value !== 'Hoy' || searchQuery.value.trim()
  if (hasFilter) return filteredBusinesses.value.slice(0, displayLimit.value)
  return businesses.value.slice(3, Math.max(3, displayLimit.value + 3))
})

const isFiltering = computed(() =>
  selectedCategory.value !== 'Todas' || selectedDate.value !== 'Hoy' || searchQuery.value.trim() !== ''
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
  selectedDate.value = 'Hoy'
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

    <!-- ── FILTER DROPDOWNS ── -->
    <div class="filter-bar">
      <!-- Category dropdown -->
      <div class="dropdown-wrap">
        <button
          class="dropdown-btn"
          :class="{ 'dropdown-btn--active': selectedCategory !== 'Todas' }"
          @click="toggleDropdown('category')"
        >
          <span class="dropdown-btn__emoji">{{ catEmoji(selectedCategory) }}</span>
          <span class="dropdown-btn__label">{{ catName(selectedCategory) }}</span>
          <span class="material-icons dropdown-btn__arrow notranslate" translate="no"
            :class="{ 'dropdown-btn__arrow--open': openDropdown === 'category' }">
            expand_more
          </span>
        </button>
        <Transition name="dd">
          <div v-if="openDropdown === 'category'" class="dropdown-menu">
            <button
              v-for="cat in categories"
              :key="cat"
              class="dropdown-item"
              :class="{ 'dropdown-item--active': selectedCategory === cat }"
              @click="selectCategory(cat)"
            >
              <span class="dropdown-item__emoji">{{ catEmoji(cat) }}</span>
              <span>{{ catName(cat) }}</span>
              <span v-if="selectedCategory === cat" class="material-icons dropdown-item__check notranslate" translate="no">check</span>
            </button>
          </div>
        </Transition>
      </div>

      <!-- Date dropdown -->
      <div class="dropdown-wrap">
        <button
          class="dropdown-btn"
          :class="{ 'dropdown-btn--active': selectedDate !== 'Todas' }"
          @click="toggleDropdown('date')"
        >
          <span class="material-icons dropdown-btn__icon notranslate" translate="no">event</span>
          <span class="dropdown-btn__label">{{ dateLabel }}</span>
          <span class="material-icons dropdown-btn__arrow notranslate" translate="no"
            :class="{ 'dropdown-btn__arrow--open': openDropdown === 'date' }">
            expand_more
          </span>
        </button>
        <Transition name="dd">
          <div v-if="openDropdown === 'date'" class="dropdown-menu">
            <button
              v-for="opt in DATE_OPTIONS"
              :key="opt.value"
              class="dropdown-item"
              :class="{ 'dropdown-item--active': selectedDate === opt.value }"
              @click="selectDate(opt.value)"
            >
              <span class="material-icons dropdown-item__icon notranslate" translate="no">{{ opt.icon }}</span>
              <span>{{ opt.label }}</span>
              <span v-if="selectedDate === opt.value" class="material-icons dropdown-item__check notranslate" translate="no">check</span>
            </button>
          </div>
        </Transition>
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
                v-for="biz in gridBusinesses"
                :key="biz.id"
                class="biz-card"
                @click="handleExplore(biz)"
              >
                <div class="biz-card__img-wrap">
                  <AppImage :src="biz.image_url" type="business" :alt="biz.name" imgClass="biz-card__img" />
                  <span class="biz-card__cat-badge">{{ catEmoji(biz.category || '') }}</span>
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
            <!-- ── FEATURED CAROUSEL ── -->
            <div v-if="featuredBusinesses.length > 0" class="featured-section">
              <p class="section-label">{{ t('discover.sections.featured') }}</p>
              <div class="feat-list">
                <div
                  v-for="biz in featuredBusinesses"
                  :key="biz.id"
                  class="feat-card"
                  @click="handleExplore(biz)"
                >
                  <AppImage :src="biz.image_url" type="business" :alt="biz.name" imgClass="feat-card__img" />
                  <div class="feat-card__premium-tag">
                    <span class="material-icons notranslate" translate="no" style="font-size: 0.8rem;">workspace_premium</span>
                    {{ t('common.premium') }}
                  </div>
                  <div class="feat-card__overlay">
                    <span class="feat-card__badge">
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
            </div>

            <!-- ── ALL PLACES GRID ── -->
            <div v-if="gridBusinesses.length > 0" class="all-section">
              <p class="section-label">{{ t('discover.sections.allPlaces') }}</p>
              <TransitionGroup name="fade" tag="div" class="biz-grid">
                <div
                  v-for="biz in gridBusinesses"
                  :key="biz.id"
                  class="biz-card"
                  @click="handleExplore(biz)"
                >
                  <div class="biz-card__img-wrap">
                    <AppImage :src="biz.image_url" type="business" :alt="biz.name" imgClass="biz-card__img" />
                    <span class="biz-card__cat-badge">{{ catEmoji(biz.category || '') }}</span>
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
  font-size: 1.625rem;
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
.search-wrap:focus-within { border-color: var(--active-color); }
.search-icon { font-size: 1.25rem; color: var(--active-color); flex-shrink: 0; }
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
   FILTER DROPDOWNS BAR
───────────────────────────── */
.filter-bar {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border-color);
  padding: 0.625rem 1.25rem;
  position: sticky;
  top: 0;
  z-index: 100;
  display: flex;
  gap: 0.625rem;
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
}

/* Dropdown wrapper — provides position context */
.dropdown-wrap {
  position: relative;
  flex: 1;
}

/* Trigger button */
.dropdown-btn {
  width: 100%;
  display: flex;
  align-items: center;
  gap: 0.375rem;
  padding: 0.5rem 0.75rem;
  background: var(--bg-primary);
  border: 1.5px solid var(--border-color);
  border-radius: 0.75rem;
  font-size: 0.8125rem;
  font-weight: 700;
  color: var(--text-secondary);
  cursor: pointer;
  font-family: inherit;
  transition: border-color 0.18s, color 0.18s, background 0.18s;
  white-space: nowrap;
  overflow: hidden;
}
.dropdown-btn--active {
  border-color: var(--active-color);
  color: var(--active-color);
  background: var(--active-bg);
}
.dropdown-btn:active { transform: scale(0.97); }

.dropdown-btn__emoji { font-size: 1rem; line-height: 1; flex-shrink: 0; }
.dropdown-btn__icon  { font-size: 1.05rem !important; flex-shrink: 0; }
.dropdown-btn__label { flex: 1; text-align: left; overflow: hidden; text-overflow: ellipsis; }
.dropdown-btn__arrow {
  font-size: 1.1rem !important;
  flex-shrink: 0;
  transition: transform 0.2s ease;
  margin-left: auto;
}
.dropdown-btn__arrow--open { transform: rotate(180deg); }

/* Dropdown menu panel */
.dropdown-menu {
  position: absolute;
  top: calc(100% + 6px);
  left: 0;
  min-width: 100%;
  background: var(--bg-secondary);
  border: 1.5px solid var(--border-color);
  border-radius: 1rem;
  padding: 0.375rem;
  z-index: 200;
  box-shadow: 0 8px 32px rgba(0,0,0,0.35);
  display: flex;
  flex-direction: column;
  gap: 0.125rem;
}

/* Individual option */
.dropdown-item {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  width: 100%;
  padding: 0.625rem 0.75rem;
  background: none;
  border: none;
  border-radius: 0.625rem;
  font-size: 0.875rem;
  font-weight: 600;
  color: var(--text-secondary);
  cursor: pointer;
  font-family: inherit;
  text-align: left;
  transition: background 0.15s, color 0.15s;
  white-space: nowrap;
}
.dropdown-item:hover  { background: var(--hover-bg); color: var(--text-primary); }
.dropdown-item--active {
  background: var(--active-bg);
  color: var(--active-color);
}

.dropdown-item__emoji { font-size: 1rem; line-height: 1; }
.dropdown-item__icon  { font-size: 1rem !important; }
.dropdown-item__check { font-size: 1rem !important; margin-left: auto; }

/* Dropdown open/close animation */
.dd-enter-active { transition: opacity 0.15s ease, transform 0.15s ease; }
.dd-leave-active { transition: opacity 0.1s ease, transform 0.1s ease; }
.dd-enter-from, .dd-leave-to { opacity: 0; transform: translateY(-6px); }

/* ─────────────────────────────
   SKELETON
───────────────────────────── */
@keyframes shimmer {
  0%   { background-position: -400px 0; }
  100% { background-position: 400px 0; }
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
  width: 120px;
  height: 14px;
  border-radius: 6px;
  margin-bottom: 0.25rem;
}
.skel-section-label--sm { margin-top: 0.5rem; }

.skel-feat-row {
  display: flex;
  gap: 0.875rem;
  overflow: hidden;
}
.skel-feat {
  flex-shrink: 0;
  width: 240px;
  height: 148px;
  border-radius: 1.125rem;
}

.skel-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 0.875rem;
}
.skel-card {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}
.skel-img {
  width: 100%;
  aspect-ratio: 4/3;
  border-radius: 1rem;
}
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
   FEATURED CAROUSEL
───────────────────────────── */
.featured-section { margin-bottom: 1.75rem; }

.feat-list {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.feat-card {
  position: relative;
  width: 100%;
  height: 180px;
  border-radius: 1.25rem;
  overflow: hidden;
  cursor: pointer;
  background: var(--card-bg);
  box-shadow: 0 8px 24px rgba(0,0,0,0.25);
  transition: transform 0.4s cubic-bezier(0.34, 1.56, 0.64, 1), box-shadow 0.3s ease, border-color 0.3s;
  border: 1.5px solid rgba(254, 231, 21, 0.15);
}
.feat-card:hover { 
  transform: translateY(-4px) scale(1.02); 
  border-color: rgba(254, 231, 21, 0.6);
  box-shadow: 0 12px 32px rgba(0,0,0,0.4), 0 0 15px rgba(254, 231, 21, 0.2);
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
.feat-card:active { transform: scale(0.97); }

.feat-card__img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
  transition: transform 12s linear;
}
.feat-card:hover .feat-card__img {
  transform: scale(1.15);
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

/* ─────────────────────────────
   ALL PLACES GRID
───────────────────────────── */
.all-section { margin-bottom: 1rem; }

.biz-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 0.875rem;
}

.biz-card {
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 1.125rem;
  overflow: hidden;
  cursor: pointer;
  display: flex;
  flex-direction: column;
  transition: transform 0.2s, box-shadow 0.2s, border-color 0.2s;
  box-shadow: 0 4px 16px rgba(0,0,0,0.12);
}
.biz-card:active {
  transform: scale(0.97);
  border-color: var(--active-color);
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
.biz-card:hover .biz-card__img { transform: scale(1.04); }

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
.empty-icon { font-size: 3.5rem; color: var(--text-secondary); opacity: 0.25; margin-bottom: 1rem; }
.empty-title { font-size: 1.125rem; font-weight: 800; color: var(--text-primary); margin: 0 0 0.5rem; }
.empty-sub { font-size: 0.875rem; color: var(--text-secondary); max-width: 260px; margin: 0; }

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
.fade-enter-active { transition: opacity 0.25s ease, transform 0.25s ease; }
.fade-leave-active { transition: opacity 0.15s ease; }
.fade-enter-from  { opacity: 0; transform: translateY(8px); }
.fade-leave-to    { opacity: 0; }
</style>
