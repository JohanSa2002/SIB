<script setup lang="ts">
import { ref, onMounted, onUnmounted, computed } from 'vue'
import { businessService } from '@/services/businessService'
import type { Business } from '@/types'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { analyticsService } from '@/services/analyticsService'
import { getImageUrl } from '@/utils/imageUrl'
import AuthGuard from '@/components/common/AuthGuard.vue'
import LoadingBranded from '@/components/common/LoadingBranded.vue'

const router = useRouter()
const { t } = useI18n()
const businesses  = ref<Business[]>([])
const isLoading   = ref(false)
const error       = ref<string | null>(null)
const searchQuery = ref('')
const selectedCategory = ref('Todas')
const selectedArea     = ref('Todas')

// ── Categorías con emoji e ícono material
const CATEGORY_META: Record<string, { emoji: string; icon: string; key: string }> = {
  'Todas':       { emoji: '✨', icon: 'apps', key: 'discover.categories.all' },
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
})

onUnmounted(() => {
  window.removeEventListener('app-refocus', handleRefocus)
})

// ── Computados
const categories = computed<string[]>(() => {
  const cats = new Set(businesses.value.map(b => b.category).filter(Boolean) as string[])
  return ['Todas', ...Array.from(cats)]
})

const areas = computed<string[]>(() => {
  const ars = new Set(businesses.value.map(b => b.area).filter(Boolean) as string[])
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
  businesses.value.slice(0, 2)
)

const gridBusinesses = computed(() => {
  const hasFilter = selectedCategory.value !== 'Todas' || selectedArea.value !== 'Todas' || searchQuery.value.trim()
  if (hasFilter) return filteredBusinesses.value
  return businesses.value.slice(2)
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

      <!-- Búsqueda -->
      <div class="search-wrap">
        <span class="material-icons search-icon">search</span>
        <input
          v-model="searchQuery"
          type="text"
          class="search-input"
          :placeholder="t('discover.searchPlaceholder')"
        />
        <button v-if="searchQuery" class="search-clear" @click="searchQuery = ''">
          <span class="material-icons">close</span>
        </button>
      </div>
    </header>

    <!-- ── FILTROS DESPLEGABLES ── -->
    <div class="discover-filters glass-effect">
      <div class="filters-row">
        <!-- Filtro Categoría -->
        <div class="filter-select-wrap">
          <span class="material-icons filter-icon">category</span>
          <select v-model="selectedCategory" class="filter-select">
            <option v-for="cat in categories" :key="cat" :value="cat">
              {{ catEmoji(cat) }} {{ catName(cat) }}
            </option>
          </select>
          <span class="material-icons select-arrow">expand_more</span>
        </div>

        <!-- Filtro Área -->
        <div class="filter-select-wrap">
          <span class="material-icons filter-icon">location_on</span>
          <select v-model="selectedArea" class="filter-select">
            <option v-for="area in areas" :key="area" :value="area">
              {{ area === 'Todas' ? t('discover.allAreas') : area }}
            </option>
          </select>
          <span class="material-icons select-arrow">expand_more</span>
        </div>
      </div>
    </div>

    <!-- ── LOADING / ERROR ── -->
    <div v-if="isLoading" class="state-center">
      <LoadingBranded :message="t('discover.loading')" icon="storefront" />
    </div>

    <div v-else-if="error" class="state-center">
      <span class="material-icons error-icon">error_outline</span>
      <p class="error-text">{{ error }}</p>
      <button class="cta-btn" @click="loadBusinesses()">
        <span class="material-icons">refresh</span>
        {{ t('common.retry') }}
      </button>
    </div>

    <template v-else>
      <div class="disc-content">
        
        <!-- Vista con Filtros -->
        <div v-if="isFiltering">
          <div class="results-bar">
            <span class="results-count">
              {{ t('discover.results', { count: filteredBusinesses.length }) }}
            </span>
            <button class="reset-btn" @click="resetFilters">
              <span class="material-icons">refresh</span>
              {{ t('common.clear') }}
            </button>
          </div>

          <AuthGuard 
            :title="t('discover.auth.title')"
            :message="t('discover.auth.message')"
          >
            <TransitionGroup v-if="filteredBusinesses.length > 0" name="fade" tag="div" class="biz-grid">
              <div v-for="biz in filteredBusinesses" :key="biz.id" class="biz-card" @click="handleExplore(biz)">
                <div class="biz-img-wrap">
                  <img :src="getImageUrl(biz.image_url, 'business')" :alt="biz.name" loading="lazy" class="biz-img" 
                    @error="(e) => (e.target as HTMLImageElement).src = getImageUrl(null, 'business')" />
                </div>
                <div class="biz-body">
                  <p class="biz-name">{{ biz.name }}</p>
                </div>
              </div>
            </TransitionGroup>

            <div v-else class="empty-state">
              <span class="material-icons empty-icon">search_off</span>
              <h2 class="empty-title">{{ t('discover.noResults') }}</h2>
              <p class="empty-sub">{{ t('discover.noResultsDesc') }}</p>
            </div>
          </AuthGuard>
        </div>

        <!-- Vista Inicio (Destacados + Todos) -->
        <div v-else>
          <AuthGuard 
            :title="t('discover.auth.title')"
            :message="t('discover.auth.message')"
          >
            <!-- Destacados -->
            <div v-if="featuredBusinesses.length > 0" class="featured-section">
              <p class="section-label">{{ t('discover.sections.featured') }}</p>
              <div class="featured-grid">
                <div v-for="biz in featuredBusinesses" :key="biz.id" class="featured-card" @click="handleExplore(biz)">
                  <img :src="getImageUrl(biz.image_url, 'business')" :alt="biz.name" loading="lazy" class="featured-img" 
                    @error="(e) => (e.target as HTMLImageElement).src = getImageUrl(null, 'business')" />
                  <div class="featured-gradient"></div>
                  <div class="featured-info">
                    <p class="featured-name">{{ biz.name }}</p>
                  </div>
                </div>
              </div>
            </div>

            <!-- Todos los lugares -->
            <div v-if="gridBusinesses.length > 0" class="all-section">
              <p class="section-label">{{ t('discover.sections.allPlaces') }}</p>
              <TransitionGroup name="fade" tag="div" class="biz-grid">
                <div v-for="biz in gridBusinesses" :key="biz.id" class="biz-card" @click="handleExplore(biz)">
                  <div class="biz-img-wrap">
                    <img :src="getImageUrl(biz.image_url, 'business')" :alt="biz.name" loading="lazy" class="biz-img" 
                      @error="(e) => (e.target as HTMLImageElement).src = getImageUrl(null, 'business')" />
                  </div>
                  <div class="biz-body">
                    <p class="biz-name">{{ biz.name }}</p>
                  </div>
                </div>
              </TransitionGroup>
            </div>

            <div v-if="businesses.length === 0" class="empty-state">
              <span class="material-icons empty-icon">storefront</span>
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
.disc-page {
  min-height: 100vh;
  background: var(--bg-primary);
  padding-bottom: 100px;
}

.disc-header {
  padding: 1.25rem 1.25rem 0.75rem;
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border-color);
  display: flex;
  flex-direction: column;
  gap: 0.875rem;
}

.disc-title {
  font-size: 1.625rem;
  font-weight: 900;
  color: var(--text-primary);
  margin: 0;
  letter-spacing: -0.02em;
}

.disc-sub {
  margin: 0.2rem 0 0;
  font-size: 0.875rem;
  color: var(--text-secondary);
  font-weight: 500;
}

.search-wrap {
  display: flex;
  align-items: center;
  gap: 0.625rem;
  background: var(--bg-primary);
  border: 1.5px solid var(--border-color);
  border-radius: 0.875rem;
  padding: 0.75rem 1.125rem;
  transition: all 0.3s ease;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
}

.search-wrap:focus-within { border-color: var(--active-color); }
.search-icon { font-size: 1.25rem; color: var(--active-color); }
.search-input {
  flex: 1;
  border: none;
  background: transparent;
  font-size: 0.9375rem;
  color: var(--text-primary);
  outline: none;
}
.search-clear { background: none; border: none; color: var(--text-secondary); cursor: pointer; display: flex; align-items: center; }

/* FILTROS */
.discover-filters {
  background: var(--bg-secondary);
  padding: 0.75rem 1.25rem;
  border-bottom: 1px solid var(--border-color);
  position: sticky;
  top: 0;
  z-index: 100;
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
}

.filters-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 0.75rem;
}

.filter-select-wrap {
  position: relative;
  display: flex;
  align-items: center;
  background: var(--bg-primary);
  border: 1.5px solid var(--border-color);
  border-radius: 0.75rem;
  padding: 0 0.75rem;
}

.filter-icon { font-size: 1.125rem; color: var(--active-color); margin-right: 0.5rem; pointer-events: none; }

.filter-select {
  flex: 1;
  border: none;
  background: transparent;
  padding: 0.625rem 1.5rem 0.625rem 0;
  font-size: 0.8125rem;
  font-weight: 700;
  color: var(--text-primary);
  appearance: none;
  cursor: pointer;
  outline: none;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.filter-select option {
  background-color: var(--bg-secondary);
  color: var(--text-primary);
}

.select-arrow { position: absolute; right: 0.5rem; font-size: 1.125rem; color: var(--text-secondary); pointer-events: none; }

/* CONTENIDO */
.disc-content {
  padding: 1.25rem;
  display: flex;
  flex-direction: column;
  gap: 1.75rem;
  max-width: 720px;
  margin: 0 auto;
}

.section-label { font-size: 1rem; font-weight: 800; color: var(--text-primary); margin: 0 0 0.875rem; }

/* CARDS */
.featured-section { margin-bottom: 1.5rem; }
.featured-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 0.75rem; }
.featured-card { position: relative; border-radius: 1.125rem; overflow: hidden; cursor: pointer; aspect-ratio: 16/9; background: var(--bg-secondary); }
.featured-img { width: 100%; height: 100%; object-fit: cover; }
.featured-gradient { position: absolute; inset: 0; background: linear-gradient(to top, rgba(0,0,0,0.7) 0%, transparent 60%); }
.featured-info { position: absolute; bottom: 0; left: 0; right: 0; padding: 0.75rem; z-index: 2; text-align: center; }
.featured-name { margin: 0; font-size: 0.9375rem; font-weight: 900; color: #ffffff; text-shadow: 0 1px 4px rgba(0,0,0,0.5); }

.biz-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 0.75rem; }
.biz-card { background: var(--bg-secondary); border: 1px solid var(--border-color); border-radius: 1rem; overflow: hidden; cursor: pointer; }
.biz-img-wrap { position: relative; aspect-ratio: 4/3; }
.biz-img { width: 100%; height: 100%; object-fit: cover; }
.biz-body { padding: 0.75rem; text-align: center; }
.biz-name { margin: 0; font-size: 0.875rem; font-weight: 800; color: var(--text-primary); line-height: 1.2; }

/* UTILS */
.results-bar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 1rem; }
.results-count { font-size: 0.8125rem; font-weight: 700; color: var(--text-secondary); }
.reset-btn { display: inline-flex; align-items: center; gap: 0.25rem; background: none; border: 1.5px solid var(--border-color); border-radius: 99px; padding: 0.3rem 0.75rem; font-size: 0.75rem; font-weight: 700; color: var(--text-secondary); cursor: pointer; }

.state-center { display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 4rem 1.25rem; gap: 1rem; text-align: center; }
.error-icon { font-size: 3.5rem; color: #ef4444; opacity: 0.8; }
.error-text { font-weight: 600; color: var(--text-secondary); }

.empty-state { display: flex; flex-direction: column; align-items: center; padding: 3rem 1.25rem; text-align: center; }
.empty-icon { font-size: 4rem; color: var(--text-secondary); opacity: 0.3; margin-bottom: 1rem; }
.empty-title { font-size: 1.25rem; font-weight: 800; color: var(--text-primary); margin-bottom: 0.5rem; }
.empty-sub { font-size: 0.875rem; color: var(--text-secondary); max-width: 280px; }

.cta-btn { display: inline-flex; align-items: center; gap: 0.5rem; padding: 0.75rem 1.5rem; background: var(--active-color); color: #101820; border: none; border-radius: 99px; font-size: 0.875rem; font-weight: 800; cursor: pointer; }

.fade-enter-active, .fade-leave-active { transition: all 0.3s ease; }
.fade-enter-from, .fade-leave-to { opacity: 0; transform: translateY(10px); }

@media (max-width: 480px) {
  .biz-grid, .featured-grid { grid-template-columns: repeat(2, 1fr); }
}
</style>
