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
const { t } = useI18n()
const businesses  = ref<Business[]>([])
const isLoading   = ref(false)
const error       = ref<string | null>(null)
const searchQuery = ref('')
const selectedCategory = ref('Todas')
const selectedArea     = ref('Todas')

// Infinite Scroll
const displayLimit = ref(12)
const observerTarget = ref<HTMLElement | null>(null)
let observer: IntersectionObserver | null = null

// ── Categorías con emoji e ícono material
const CATEGORY_META: Record<string, { emoji: string; icon: string; key: string }> = {
  'Todas':       { emoji: '⭐', icon: 'grade', key: 'discover.categories.all' },
  'Restaurante': { emoji: '🍽️', icon: 'restaurant', key: 'discover.categories.restaurant' },
  'Hotel':       { emoji: '🏨', icon: 'hotel', key: 'discover.categories.hotel' },
  'Café':        { emoji: '☕', icon: 'local_cafe', key: 'discover.categories.cafe' },
  'Comercio':    { emoji: '🏪', icon: 'store', key: 'discover.categories.commerce' },
  'Turismo':     { emoji: '🌄', icon: 'landscape', key: 'discover.categories.tourism' },
  'Bebidas':     { emoji: '🍹', icon: 'local_bar', key: 'discover.categories.drinks' },
}

function catName(cat: string) {
  const meta = CATEGORY_META[cat]
  return meta ? t(meta.key) : cat
}

function catEmoji(cat: string) {
  return CATEGORY_META[cat]?.emoji ?? '📍'
}

async function loadBusinesses(silent = false) {
  if (!silent || businesses.value.length === 0) {
    isLoading.value = true
  }
  error.value = null
  try {
    businesses.value = await businessService.getAllBusinesses()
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
  if (observer) {
    observer.disconnect()
  }
})

watch([selectedCategory, selectedArea, searchQuery], () => {
  displayLimit.value = 12
})

// ── Computados
const categories = computed<string[]>(() => {
  const cats = new Set(businesses.value.map(b => b.category || '').filter(Boolean))
  return ['Todas', ...Array.from(cats)]
})

const areas = computed<string[]>(() => {
  const ars = new Set(businesses.value.map(b => b.area || '').filter(Boolean))
  const sorted = Array.from(ars).sort()
  return ['Todas', ...sorted]
})

const filteredBusinesses = computed(() => {
  let list = businesses.value
  if (selectedCategory.value !== 'Todas')
    list = list.filter(b => b.category === selectedCategory.value)
  if (selectedArea.value !== 'Todas')
    list = list.filter(b => b.area === selectedArea.value)
  if (searchQuery.value.trim())
    list = list.filter(b =>
      b.name.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      (b.area && b.area.toLowerCase().includes(searchQuery.value.toLowerCase())) ||
      (b.category && b.category.toLowerCase().includes(searchQuery.value.toLowerCase()))
    )
  return list
})

const featuredBusinesses = computed(() =>
  businesses.value.filter(b => b.is_featured).slice(0, 5)
)

const gridBusinesses = computed(() => {
  const hasFilter = selectedCategory.value !== 'Todas' || selectedArea.value !== 'Todas' || searchQuery.value.trim()
  if (hasFilter) return filteredBusinesses.value.slice(0, displayLimit.value)
  return businesses.value.slice(3, Math.max(3, displayLimit.value + 3))
})

const isFiltering = computed(() =>
  selectedCategory.value !== 'Todas' || selectedArea.value !== 'Todas' || searchQuery.value.trim() !== ''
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
  selectedArea.value = 'Todas'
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

    <!-- ── FILTER CHIPS ── -->
    <div class="filter-bar">
      <!-- Category chips -->
      <div class="chips-scroll">
        <button
          v-for="cat in categories"
          :key="cat"
          class="chip"
          :class="{ 'chip--active': selectedCategory === cat }"
          @click="selectedCategory = cat"
        >
          <span class="chip-emoji">{{ catEmoji(cat) }}</span>
          <span>{{ catName(cat) }}</span>
        </button>
      </div>

      <!-- Area chips (only shown if there are multiple areas) -->
      <div v-if="areas.length > 2" class="chips-scroll chips-scroll--areas">
        <button
          v-for="area in areas"
          :key="area"
          class="chip chip--sm"
          :class="{ 'chip--active': selectedArea === area }"
          @click="selectedArea = area"
        >
          {{ area === 'Todas' ? t('discover.allAreas') : area }}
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
                  <p class="biz-card__name">{{ biz.name }}</p>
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
              <div class="feat-scroll">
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
                    <p class="feat-card__name">{{ biz.name }}</p>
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
                    <p class="biz-card__name">{{ biz.name }}</p>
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
   FILTER CHIPS BAR
───────────────────────────── */
.filter-bar {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border-color);
  padding: 0.625rem 0 0.75rem;
  position: sticky;
  top: 0;
  z-index: 100;
  display: flex;
  flex-direction: column;
  gap: 0.375rem;
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
}

.chips-scroll {
  display: flex;
  gap: 0.5rem;
  overflow-x: auto;
  padding: 0 1.25rem;
  scrollbar-width: none;
  -ms-overflow-style: none;
}
.chips-scroll::-webkit-scrollbar { display: none; }

.chips-scroll--areas { padding-top: 0; }

.chip {
  display: inline-flex;
  align-items: center;
  gap: 0.3125rem;
  padding: 0.4375rem 0.875rem;
  background: var(--bg-primary);
  border: 1.5px solid var(--border-color);
  border-radius: 99px;
  font-size: 0.8125rem;
  font-weight: 700;
  color: var(--text-secondary);
  cursor: pointer;
  white-space: nowrap;
  flex-shrink: 0;
  transition: background 0.18s, border-color 0.18s, color 0.18s;
  font-family: inherit;
}
.chip:active { transform: scale(0.96); }

.chip--active {
  background: var(--active-color);
  border-color: var(--active-color);
  color: #101820;
}

.chip--sm {
  padding: 0.3125rem 0.75rem;
  font-size: 0.75rem;
}

.chip-emoji { font-size: 0.9375rem; line-height: 1; }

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

.feat-scroll {
  display: flex;
  gap: 0.875rem;
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  scrollbar-width: none;
  -ms-overflow-style: none;
  /* allow cards to extend slightly past container edge */
  margin: 0 -1.25rem;
  padding: 0 1.25rem 0.25rem;
  scroll-padding: 0 1.25rem;
}
.feat-scroll::-webkit-scrollbar { display: none; }
.feat-scroll::after {
  content: '';
  flex-shrink: 0;
  width: 1.25rem;
}

.feat-card {
  position: relative;
  flex-shrink: 0;
  width: 260px;
  height: 160px;
  border-radius: 1.25rem;
  overflow: hidden;
  cursor: pointer;
  scroll-snap-align: start;
  background: var(--card-bg);
  box-shadow: 0 8px 24px rgba(0,0,0,0.25);
  transition: transform 0.4s cubic-bezier(0.34, 1.56, 0.64, 1), box-shadow 0.3s ease, border-color 0.3s;
  border: 1px solid rgba(254, 231, 21, 0.15);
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
  padding: 0.2rem 0.5rem;
  letter-spacing: 0.01em;
  margin-bottom: 0.25rem;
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
