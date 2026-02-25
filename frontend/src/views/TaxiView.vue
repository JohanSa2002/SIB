<script setup lang="ts">
import { onMounted, ref, computed, watch, nextTick } from 'vue'
import { useI18n } from 'vue-i18n'
import { useTaxiStore } from '@/stores/taxi'
import { useShuttleStore } from '@/stores/shuttle'
import { analyticsService } from '@/services/analyticsService'
import { API_URL } from '@/services/apiClient'
import type { Taxi, Shuttle } from '@/types'
import FavoriteButton from '@/components/FavoriteButton.vue'

const { t } = useI18n()
const taxiStore = useTaxiStore()
const shuttleStore = useShuttleStore()

const currentTab = ref<'local' | 'intercity'>('local')
const selectedZone = ref('all')
const selectedShift = ref('all')
const onlyEnglish = ref(false)

const corregimientos = ['all', 'Boquete', 'David - Boquete', 'Boquete - David', 'Aeropuerto - Boquete']
const shifts = ['all', 'dia', 'tarde', 'noche']

// Shuttle Filters
const shuttleRouteFilter = ref('all')
const shuttleTypeFilter = ref('all')
const expandedShuttleId = ref<string | null>(null)
const shuttleRefs = ref<Record<string, any>>({})

const setShuttleRef = (el: any, id: string) => {
  if (el) shuttleRefs.value[id] = el
}

watch(expandedShuttleId, async (newVal) => {
  if (newVal) {
    await nextTick()
    const el = shuttleRefs.value[newVal]
    if (el) {
      // Small timeout to wait for the CSS height transition if any
      setTimeout(() => {
        el.scrollIntoView({ behavior: 'smooth', block: 'center' })
      }, 100)
    }
  }
})

const shuttleRoutes = computed(() => {
  const routes = shuttleStore.shuttles.map(s => `${s.origin} - ${s.destination}`)
  return [...new Set(routes)].sort()
})

const filteredShuttles = computed(() => {
  return shuttleStore.shuttles.filter(shuttle => {
    const routeName = `${shuttle.origin} - ${shuttle.destination}`
    const matchesRoute = shuttleRouteFilter.value === 'all' || routeName === shuttleRouteFilter.value
    const matchesType = shuttleTypeFilter.value === 'all' || shuttle.trip_type === shuttleTypeFilter.value
    return matchesRoute && matchesType
  })
})

onMounted(async () => {
  analyticsService.logEvent({ event_name: 'screen_view', screen_name: 'TransportHub' })
  await Promise.all([
    taxiStore.loadTaxis(),
    shuttleStore.loadShuttles()
  ])
})

const filteredTaxis = computed(() => {
  return taxiStore.taxis.filter(taxi => {
    const matchesZone = selectedZone.value === 'all' || taxi.corregimiento === selectedZone.value
    const matchesShift = selectedShift.value === 'all' || taxi.shift === selectedShift.value
    const matchesEnglish = !onlyEnglish.value || taxi.english_speaking
    return matchesZone && matchesShift && matchesEnglish
  })
})

function getImageUrl(path?: string) {
  if (!path) return `https://ui-avatars.com/api/?name=Taxi&background=fee715&color=101820`
  if (path.startsWith('http')) return path
  return `${API_URL}${path.startsWith('/') ? '' : '/'}${path}`
}

const handleCall = (taxi: Taxi) => {
  analyticsService.logEvent({ 
    event_name: 'taxi_click', 
    item_id: taxi.owner_name,
    properties: { 
      action: 'call',
      taxi_id: taxi.id,
      plate: taxi.license_plate
    }
  })
  window.location.href = `tel:${taxi.phone_number}`
}

const handleReserve = (shuttle: Shuttle) => {
  analyticsService.logEvent({ 
    event_name: 'shuttle_contact', 
    item_id: shuttle.id,
    properties: { action: 'whatsapp', route: shuttle.route_name }
  })
  const message = encodeURIComponent(`Hola SIBU, me gustaría reservar un cupo para la ruta: ${shuttle.route_name}.`)
  window.open(`https://wa.me/${shuttle.contact_whatsapp.replace(/\+/g, '')}?text=${message}`, '_blank')
}

const handleCallShuttle = (shuttle: Shuttle) => {
  analyticsService.logEvent({ 
    event_name: 'shuttle_contact', 
    item_id: shuttle.id,
    properties: { action: 'call', route: shuttle.route_name }
  })
}

function getShiftLabel(shift: string) {
  if (shift === 'dia') return t('taxi.dayShift')
  if (shift === 'tarde') return t('taxi.afternoonShift')
  if (shift === 'noche') return t('taxi.nightShift')
  return shift
}
</script>

<template>
  <div class="taxi-view">
    <header class="header-main">
      <h1 class="brand-title">{{ t('taxi.title') }}</h1>
      <!-- Tab Switcher Premium -->
      <div class="hub-tabs">
        <div class="tabs-background">
          <button 
            class="hub-tab" 
            :class="{ active: currentTab === 'local' }" 
            @click="currentTab = 'local'"
          >
            <span class="material-icons">local_taxi</span>
            {{ t('taxi.tabLocal') }}
          </button>
          <button 
            class="hub-tab" 
            :class="{ active: currentTab === 'intercity' }" 
            @click="currentTab = 'intercity'"
          >
            <span class="material-icons">directions_bus</span>
            {{ t('taxi.tabIntercity') }}
          </button>
          <div class="tab-slider" :style="{ left: currentTab === 'local' ? '4px' : 'calc(50% + 2px)' }"></div>
        </div>
      </div>
    </header>

    <!-- TAB 1: LOCAL TAXIS -->
    <template v-if="currentTab === 'local'">
      <div class="filters-container">
        <div class="filter-card">
          <div class="selectors-side">
            <div class="select-group">
              <span class="material-icons">location_on</span>
              <select v-model="selectedZone">
                <option value="all">{{ t('taxi.allZones') }}</option>
                <option v-for="zone in corregimientos.filter(z => z !== 'all')" :key="zone" :value="zone">{{ zone }}</option>
              </select>
            </div>
            <div class="select-group">
              <span class="material-icons">schedule</span>
              <select v-model="selectedShift">
                <option value="all">{{ t('taxi.shift') }}</option>
                <option v-for="s in shifts.filter(x => x !== 'all')" :key="s" :value="s">{{ getShiftLabel(s) }}</option>
              </select>
            </div>
          </div>
          <div class="lang-toggle-side">
            <span class="lang-text">{{ t('taxi.englishLabel') }}</span>
            <label class="checkbox-container">
              <input type="checkbox" v-model="onlyEnglish">
              <span class="checkmark"></span>
            </label>
          </div>
        </div>
      </div>
      
      <div v-if="taxiStore.isLoading" class="state-container">
        <span class="material-icons spin">refresh</span>
        <p>{{ t('taxi.loadingTaxis') }}</p>
      </div>
      
      <div v-else-if="taxiStore.error" class="state-container">
        <span class="material-icons">error_outline</span>
        <p>{{ taxiStore.error }}</p>
        <button class="retry-btn" @click="taxiStore.loadTaxis()">
          <span class="material-icons">refresh</span>
          Reintentar
        </button>
      </div>
      
      <div v-else class="taxis-grid">
        <div v-for="taxi in filteredTaxis" :key="taxi.id" class="taxi-card-new">
          <div class="card-top">
            <div class="driver-avatar">
              <img :src="getImageUrl(taxi.image_url)" alt="Driver">
            </div>
            <div class="driver-info">
              <h3>{{ taxi.owner_name }}</h3>
              <div class="rating-stars">
                <span v-for="i in 5" :key="i" class="material-icons">
                  {{ i <= (taxi.rating || 5) ? 'star' : 'star_border' }}
                </span>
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

          <div class="card-mid">
            <div class="contact-info">
              <span class="material-icons ph-icon">phone</span>
              <span class="phone-num"> {{ taxi.phone_number }} </span>
            </div>
          </div>

          <div class="card-bottom">
            <button class="call-btn-main" @click="handleCall(taxi)">
              <span class="material-icons">phone_in_talk</span>
              {{ t('taxi.callNow') }}
            </button>
          </div>
        </div>

        <div v-if="filteredTaxis.length === 0" class="empty-state">
          <span class="material-icons">no_accounts</span>
          <p>{{ t('taxi.noTaxisAvailable') }}</p>
        </div>
      </div>
    </template>

    <!-- TAB 2: INTERCITY SHUTTLES -->
    <template v-else>
      <div class="filters-container">
        <div class="filter-card">
          <div class="selectors-side">
            <div class="select-group">
              <span class="material-icons">route</span>
              <select v-model="shuttleRouteFilter">
                <option value="all">{{ t('shuttle.allRoutes') }}</option>
                <option v-for="route in shuttleRoutes" :key="route" :value="route">{{ route }}</option>
              </select>
            </div>
            <div class="select-group">
              <span class="material-icons">sync_alt</span>
              <select v-model="shuttleTypeFilter">
                <option value="all">{{ t('shuttle.tripType') }}</option>
                <option value="one_way">{{ t('shuttle.oneWay') }}</option>
                <option value="round_trip">{{ t('shuttle.roundTrip') }}</option>
                <option value="both">{{ t('shuttle.both') }}</option>
              </select>
            </div>
          </div>
        </div>
      </div>

      <div v-if="shuttleStore.isLoading" class="state-container">
        <span class="material-icons spin">refresh</span>
        <p>{{ t('taxi.loadingTaxis') }}</p>
      </div>

      <div v-else-if="shuttleStore.error" class="state-container">
        <span class="material-icons">error_outline</span>
        <p>{{ shuttleStore.error }}</p>
      </div>

      <div v-else class="shuttles-grid">
        <!-- OVERLAY BACKDROP when a card is expanded -->
        <Teleport to="body">
          <div 
            v-if="expandedShuttleId !== null" 
            class="shuttle-modal-backdrop"
            @click="expandedShuttleId = null"
          ></div>
        </Teleport>

        <div 
          v-for="shuttle in filteredShuttles" 
          :key="shuttle.id" 
          :ref="el => setShuttleRef(el, shuttle.id)"
          class="shuttle-card"
          :class="{ expanded: expandedShuttleId === shuttle.id }"
          :style="{ backgroundImage: `url(${shuttle.image_url || 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?auto=format&fit=crop&q=80&w=2069'})` }"
          @click="() => { 
            expandedShuttleId = expandedShuttleId === shuttle.id ? null : shuttle.id;
            if (expandedShuttleId === shuttle.id) {
              analyticsService.logEvent({ event_name: 'shuttle_view', item_id: shuttle.id });
            }
          }"
        >
          <!-- Collapsed info (always visible) -->
          <div class="shuttle-main-info">
            <div class="shuttle-header-mini">
              <div class="company-badge" v-if="shuttle.company_name">
                <span class="material-icons">business</span>
                {{ shuttle.company_name }}
              </div>
              <div class="price-pill">
                <span class="currency">$</span>
                <span class="amount">{{ shuttle.price_per_person }}</span>
                <span class="price-pill-label">/p</span>
              </div>
              <div class="shuttle-fav-wrap" @click.stop>
                <FavoriteButton 
                  item-type="route" 
                  :item-id="shuttle.id" 
                  :item-name="shuttle.route_name"
                  :item-image="shuttle.image_url || undefined"
                />
              </div>
            </div>

            <div class="shuttle-route-compact" v-if="shuttle.origin && shuttle.destination">
              <span class="route-text">{{ shuttle.origin }}</span>
              <span class="material-icons route-arrow">east</span>
              <span class="route-text">{{ shuttle.destination }}</span>
            </div>

            <div class="shuttle-tags">
              <div class="vehicle-tag-mini">
                <span class="material-icons">directions_bus</span>
                {{ shuttle.vehicle_type }}
              </div>
              <div class="expand-indicator">
                <span class="material-icons">{{ expandedShuttleId === shuttle.id ? 'expand_less' : 'expand_more' }}</span>
              </div>
            </div>
          </div>

          <!-- EXPANDED CONTENT -->
          <div class="shuttle-details" v-if="expandedShuttleId === shuttle.id" @click.stop>
            <div class="shuttle-separator"></div>

            <div class="shuttle-body">
              <div class="info-row">
                <span class="material-icons">schedule</span>
                <div>
                  <p class="label">{{ t('shuttle.duration') }}</p>
                  <p class="value">{{ shuttle.estimated_duration }}</p>
                </div>
              </div>
              <div class="info-row">
                <span class="material-icons">event</span>
                <div>
                  <p class="label">{{ t('shuttle.departure') }}</p>
                  <p class="value">{{ shuttle.departure_times }}</p>
                </div>
              </div>
              <div class="info-row" v-if="shuttle.english_speaking">
                <span class="material-icons">g_translate</span>
                <div>
                  <p class="label">IDIOMA</p>
                  <p class="value">Español · English</p>
                </div>
              </div>
            </div>

            <!-- Precios prominentes -->
            <div class="price-block">
              <div class="price-row-main">
                <span class="price-amount-big">${{ shuttle.price_per_person }}</span>
                <span class="price-label-big">{{ t('shuttle.perPerson') }}</span>
              </div>
              <div class="price-row-secondary" v-if="shuttle.price_private_trip">
                <span class="material-icons price-icon-secondary">directions_car</span>
                <span class="price-amount-secondary">${{ shuttle.price_private_trip }}</span>
                <span class="price-label-secondary">viaje privado</span>
              </div>
            </div>

            <!-- Botones de contacto (full width) -->
            <div class="contact-buttons">
              <a 
                v-if="shuttle.phone_number"
                :href="'tel:' + shuttle.phone_number" 
                class="contact-btn btn-call"
                @click.stop="handleCallShuttle(shuttle)"
              >
                <span class="material-icons">phone_in_talk</span>
                <span>Llamar</span>
              </a>
              <button 
                class="contact-btn btn-whatsapp" 
                @click.stop="handleReserve(shuttle)"
              >
                <span class="material-icons">chat</span>
                <span>WhatsApp</span>
              </button>
            </div>
          </div>
        </div>

        <div v-if="filteredShuttles.length === 0" class="empty-state">
          <span class="material-icons">directions_bus_filled</span>
          <p>{{ t('shuttle.noShuttles') }}</p>
        </div>
      </div>
    </template>
  </div>
</template>

<style scoped>
/* Transport Hub Tabs */
.hub-tabs {
  margin-top: 24px;
  display: flex;
  justify-content: center;
}

.tabs-background {
  background: var(--bg-secondary);
  padding: 4px;
  border-radius: 16px;
  display: flex;
  position: relative;
  border: 1px solid var(--border-color);
  width: 100%;
  max-width: 400px;
}

.hub-tab {
  flex: 1;
  padding: 12px;
  border: none;
  background: transparent;
  color: var(--text-secondary);
  font-weight: 700;
  font-size: 0.9rem;
  cursor: pointer;
  z-index: 2;
  transition: color 0.3s;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}

.hub-tab.active {
  color: #101820 !important;
}

.hub-tab .material-icons {
  font-size: 18px;
}

.tab-slider {
  position: absolute;
  top: 4px;
  bottom: 4px;
  width: calc(50% - 6px);
  background: #FEE715;
  border-radius: 12px;
  transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
  z-index: 1;
  box-shadow: 0 4px 15px rgba(254, 231, 21, 0.4);
}
.retry-btn {
  margin-top: 1rem;
  padding: 10px 20px;
  background: var(--active-color);
  color: #101820;
  border: none;
  border-radius: 12px;
  font-weight: 800;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 8px;
  transition: transform 0.2s;
}
.retry-btn:active {
  transform: scale(0.95);
}
.retry-btn .material-icons {
  font-size: 18px;
}

/* =============================================
   SHUTTLE CARDS — DISEÑO PREMIUM CON FOTO
   ============================================= */

/* Backdrop modal al expandir */
.shuttle-modal-backdrop {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.65);
  backdrop-filter: blur(6px);
  -webkit-backdrop-filter: blur(6px);
  z-index: 50;
  animation: fadeIn 0.25s ease;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to   { opacity: 1; }
}

/* Grid de cards */
.shuttles-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
  gap: 16px;
  padding: 20px 16px;
  position: relative;
}

/* ---- La tarjeta base ---- */
.shuttle-card {
  border-radius: 20px;
  overflow: hidden;
  border: 1px solid rgba(255,255,255,0.12);
  background-size: cover;
  background-position: center;
  position: relative;
  min-height: 170px;
  display: flex;
  flex-direction: column;
  transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
  cursor: pointer;
}

/* Overlay oscuro base (compacto) */
.shuttle-card::before {
  content: "";
  position: absolute;
  inset: 0;
  background: linear-gradient(
    to top,
    rgba(0, 0, 0, 0.93) 0%,
    rgba(0, 0, 0, 0.65) 55%,
    rgba(0, 0, 0, 0.30) 100%
  );
  z-index: 0;
  transition: background 0.4s ease;
}

/* Cuando está expandida, reforzar el overlay inferior */
.shuttle-card.expanded {
  border-color: #FEE715;
  box-shadow: 0 0 0 2px #FEE715, 0 24px 50px rgba(0, 0, 0, 0.7);
  z-index: 60;
  position: relative;
}

.shuttle-card.expanded::before {
  background: linear-gradient(
    to top,
    rgba(0, 0, 0, 0.97) 0%,
    rgba(0, 0, 0, 0.80) 45%,
    rgba(0, 0, 0, 0.40) 100%
  );
}

/* Todos los hijos van sobre el overlay */
.shuttle-main-info,
.shuttle-details {
  position: relative;
  z-index: 1;
  padding: 18px 20px;
}

.shuttle-main-info {
  padding-bottom: 14px;
}

/* Fila superior: badge empresa + precio */
.shuttle-header-mini {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 14px;
}

.company-badge {
  display: flex;
  align-items: center;
  gap: 6px;
  background: rgba(0, 0, 0, 0.60);
  color: #FEE715;
  padding: 5px 11px;
  border-radius: 10px;
  font-size: 0.75rem;
  font-weight: 800;
  border: 1px solid rgba(254, 231, 21, 0.45);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  text-shadow: 0 1px 4px rgba(0,0,0,0.8);
  letter-spacing: 0.02em;
}

.company-badge .material-icons {
  font-size: 14px;
}

.price-pill {
  background: #FEE715;
  color: #101820;
  padding: 5px 11px;
  border-radius: 10px;
  font-weight: 900;
  font-size: 1rem;
  display: flex;
  align-items: baseline;
  gap: 1px;
  box-shadow: 0 4px 12px rgba(254, 231, 21, 0.35);
}

.price-pill .currency {
  font-size: 0.8rem;
  font-weight: 900;
}

.price-pill .amount {
  font-size: 1rem;
  font-weight: 900;
}

.price-pill-label {
  font-size: 0.7rem;
  font-weight: 700;
  margin-left: 1px;
  opacity: 0.75;
}

/* Ruta origen → destino */
.shuttle-route-compact {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 1.1rem;
  font-weight: 900;
  color: #ffffff;
  text-shadow: 0 2px 8px rgba(0,0,0,0.9), 0 0 20px rgba(0,0,0,0.6);
  margin-bottom: 14px;
  letter-spacing: -0.01em;
}

.route-text {
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.route-arrow {
  color: #FEE715;
  font-size: 20px;
  flex-shrink: 0;
  filter: drop-shadow(0 0 4px rgba(254,231,21,0.6));
}

/* Fila inferior: tipo vehículo + expand arrow */
.shuttle-tags {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.vehicle-tag-mini {
  padding: 5px 10px;
  background: rgba(255, 255, 255, 0.12);
  backdrop-filter: blur(6px);
  -webkit-backdrop-filter: blur(6px);
  border-radius: 8px;
  font-size: 0.72rem;
  font-weight: 700;
  display: flex;
  align-items: center;
  gap: 6px;
  color: #ffffff;
  text-shadow: 0 1px 4px rgba(0,0,0,0.8);
  border: 1px solid rgba(255, 255, 255, 0.20);
}

.vehicle-tag-mini .material-icons {
  font-size: 15px;
  color: #FEE715;
}

.expand-indicator {
  color: #FEE715;
  display: flex;
  align-items: center;
  filter: drop-shadow(0 0 4px rgba(254,231,21,0.5));
}

/* =============================================
   CONTENIDO EXPANDIDO
   ============================================= */
.shuttle-details {
  padding-top: 0;
  animation: slideDown 0.3s ease-out;
}

@keyframes slideDown {
  from { opacity: 0; transform: translateY(-8px); }
  to   { opacity: 1; transform: translateY(0); }
}

/* Separador dashed */
.shuttle-separator {
  height: 1px;
  background: linear-gradient(to right, transparent, rgba(255,255,255,0.25), transparent);
  margin: 0 20px 16px;
}

.shuttle-body {
  padding: 0 20px;
  display: flex;
  flex-direction: column;
  gap: 14px;
  margin-bottom: 20px;
}

.info-row {
  display: flex;
  align-items: center;
  gap: 12px;
}

.info-row .material-icons {
  color: #FEE715;
  font-size: 22px;
  flex-shrink: 0;
  filter: drop-shadow(0 0 4px rgba(254,231,21,0.4));
}

.info-row .label {
  font-size: 0.65rem;
  color: rgba(255, 255, 255, 0.55);
  margin: 0;
  text-transform: uppercase;
  font-weight: 700;
  letter-spacing: 0.06em;
}

.info-row .value {
  font-size: 0.95rem;
  color: #ffffff;
  margin: 2px 0 0;
  font-weight: 700;
  text-shadow: 0 1px 6px rgba(0,0,0,0.9);
}

/* ---- Bloque de precios ---- */
.price-block {
  padding: 14px 20px;
  background: rgba(0, 0, 0, 0.40);
  border-top: 1px solid rgba(255,255,255,0.08);
  border-bottom: 1px solid rgba(255,255,255,0.08);
  margin-bottom: 16px;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.price-row-main {
  display: flex;
  align-items: baseline;
  gap: 8px;
}

.price-amount-big {
  font-size: 2rem;
  font-weight: 900;
  color: #FEE715;
  text-shadow: 0 0 20px rgba(254,231,21,0.4), 0 2px 8px rgba(0,0,0,0.9);
  line-height: 1;
}

.price-label-big {
  font-size: 0.85rem;
  color: rgba(255,255,255,0.75);
  font-weight: 600;
  text-shadow: 0 1px 4px rgba(0,0,0,0.8);
}

.price-row-secondary {
  display: flex;
  align-items: center;
  gap: 6px;
}

.price-icon-secondary {
  font-size: 16px;
  color: rgba(255,255,255,0.55);
}

.price-amount-secondary {
  font-size: 1rem;
  font-weight: 800;
  color: rgba(255,255,255,0.85);
  text-shadow: 0 1px 4px rgba(0,0,0,0.8);
}

.price-label-secondary {
  font-size: 0.78rem;
  color: rgba(255,255,255,0.55);
  font-weight: 600;
}

/* ---- Botones de contacto ---- */
.contact-buttons {
  display: flex;
  gap: 10px;
  padding: 0 20px 20px;
}

.contact-btn {
  flex: 1;
  height: 52px;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  font-size: 0.95rem;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.25s cubic-bezier(0.4, 0, 0.2, 1);
  text-decoration: none;
  border: none;
  letter-spacing: 0.01em;
}

.btn-call {
  background: rgba(255, 255, 255, 0.10);
  color: #ffffff;
  border: 1.5px solid rgba(255, 255, 255, 0.30);
  backdrop-filter: blur(6px);
  -webkit-backdrop-filter: blur(6px);
  text-shadow: 0 1px 4px rgba(0,0,0,0.6);
}

.btn-call:hover {
  background: rgba(255, 255, 255, 0.18);
  border-color: rgba(255, 255, 255, 0.50);
  transform: translateY(-2px);
}

.btn-call .material-icons { font-size: 20px; }

.btn-whatsapp {
  background: #25d366;
  color: #ffffff;
  box-shadow: 0 6px 20px rgba(37, 211, 102, 0.35);
}

.btn-whatsapp:hover {
  background: #1ebe5a;
  box-shadow: 0 8px 24px rgba(37, 211, 102, 0.50);
  transform: translateY(-2px);
}

.btn-whatsapp .material-icons { font-size: 20px; }

/* Original Styles */
.taxi-view {
  min-height: 100vh;
  position: relative;
  padding: 0 0 150px; /* Aumentado para evitar solapamiento con BottomNav */
}

.taxi-view {
  min-height: 100vh;
  position: relative;
  padding: 0 0 150px;
}

/* Tarjetas claras y elegantes */
.filter-card,
.taxi-card-new {
  background: var(--card-bg);
  border: 1px solid var(--border-color);
}

/* SHUTTLE CARD PREMIUM CON FONDO */
.shuttle-card {
  border-radius: 20px;
  overflow: hidden;
  border: 1px solid var(--border-color);
  background-size: cover;
  background-position: center;
  position: relative;
  min-height: 160px;
  display: flex;
  flex-direction: column;
  transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
  cursor: pointer;
}

.shuttle-card::before {
  content: "";
  position: absolute;
  inset: 0;
  /* Gradiente más fuerte para mejor contraste sobre cualquier imagen */
  background: linear-gradient(
    to top,
    rgba(0,0,0,0.92) 0%,
    rgba(0,0,0,0.65) 50%,
    rgba(0,0,0,0.45) 100%
  );
  z-index: 0;
}

.shuttle-main-info, .shuttle-details {
  position: relative;
  z-index: 1;
  padding: 20px;
}

.header-main {
    padding: 24px 16px;
    text-align: center;
}

.brand-title {
    color: var(--header-text);
    font-size: 1.5rem;
    font-weight: 800;
    margin: 0;
}

.filters-container {
    padding: 0 16px 24px;
}

.filter-card {
    background: var(--card-bg);
    border-radius: 20px;
    padding: 16px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    border: 1px solid var(--border-color);
    box-shadow: 0 2px 8px var(--shadow);
}

.selectors-side {
    flex: 1;
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.select-group {
    background: var(--bg-secondary);
    border: 1.5px solid #fee715;
    border-radius: 12px;
    padding: 8px 12px;
    display: flex;
    align-items: center;
    gap: 10px;
}

.select-group .material-icons {
    color: #fee715;
    font-size: 20px;
}

.select-group select {
    background: transparent;
    border: none;
    color: var(--text-primary);
    width: 100%;
    font-size: 0.9rem;
    outline: none;
}

.select-group select option {
    background: var(--card-bg);
    color: var(--text-primary);
}

.lang-toggle-side {
    padding-left: 20px;
    text-align: center;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 8px;
}

.lang-text {
    color: var(--text-primary);
    font-weight: 700;
    font-size: 0.9rem;
}

/* Custom Checkbox */
.checkbox-container {
    display: block;
    position: relative;
    width: 28px;
    height: 28px;
    cursor: pointer;
}

.checkbox-container input {
    visibility: hidden;
    width: 0;
    height: 0;
}

.checkmark {
    position: absolute;
    top: 0;
    left: 0;
    height: 28px;
    width: 28px;
    background-color: transparent;
    border: 2px solid #fee715;
    border-radius: 4px;
    transition: all 0.2s ease;
}

.checkbox-container input:checked ~ .checkmark {
    background-color: #fee715;
}

.checkmark:after {
    content: "";
    position: absolute;
    display: none;
}

.checkbox-container input:checked ~ .checkmark:after {
    display: block;
}

.checkbox-container .checkmark:after {
    left: 9px;
    top: 5px;
    width: 6px;
    height: 12px;
    border: solid #101820;
    border-width: 0 3px 3px 0;
    transform: rotate(45deg);
}

/* Grid & Cards */
.taxis-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
    gap: 24px;
    padding: 24px 0;
}

.taxi-card-new {
    background: var(--card-bg);
    backdrop-filter: blur(8px);
    -webkit-backdrop-filter: blur(8px);
    border-radius: 20px;
    padding: 16px;
    border: 1px solid var(--border-color);
    transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
    position: relative;
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.taxi-card-new:hover {
    transform: translateY(-8px);
    border-color: var(--active-color);
    box-shadow: 0 20px 40px rgba(0,0,0,0.4);
}

.card-top {
    display: flex;
    align-items: center;
    gap: 16px;
    position: relative;
}

.driver-avatar {
    width: 44px;
    height: 44px;
    border-radius: 12px;
    overflow: hidden;
    background: var(--bg-secondary);
    border: 2px solid var(--border-color);
    display: flex;
    align-items: center;
    justify-content: center;
}

.driver-avatar img {
    width: 100%;
    height: 100%;
    object-fit: cover;
}

.driver-info h3 {
    margin: 0 0 2px;
    color: var(--text-primary);
    font-size: 1rem;
    font-weight: 800;
    letter-spacing: -0.01em;
}

.rating-stars {
    display: flex;
    gap: 4px;
}

.rating-stars .material-icons {
    color: var(--active-color);
    font-size: 18px;
    filter: drop-shadow(0 0 5px rgba(254, 231, 21, 0.5));
}

.fav-icon-wrapper {
    position: absolute;
    top: -4px;
    right: -4px;
}

.card-mid {
    padding: 12px 16px;
    background: var(--bg-secondary);
    border-radius: 16px;
    border: 1px solid var(--border-color);
}

.contact-info {
    display: flex;
    align-items: center;
    gap: 12px;
}

.ph-icon {
    color: var(--active-color);
    font-size: 20px;
}

.phone-num {
    color: var(--text-primary);
    font-size: 1rem;
    font-weight: 700;
}

.call-btn-main {
    width: 100%;
    padding: 18px;
    background: linear-gradient(135deg, #fee715 0%, #facc15 100%);
    color: #101820;
    border: none;
    border-radius: 16px;
    font-size: 1rem;
    font-weight: 900;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;
    cursor: pointer;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
    box-shadow: 0 10px 20px rgba(254, 231, 21, 0.15);
}

.call-btn-main:hover {
    transform: translateY(-4px);
    box-shadow: 0 15px 30px rgba(254, 231, 21, 0.25);
}

.state-container, .empty-state {
    padding: 100px 24px;
    text-align: center;
    background: var(--header-bg);
    border-radius: 32px;
    border: 2px dashed var(--border-color);
}

.state-container .material-icons, .empty-state .material-icons {
    font-size: 64px;
    margin-bottom: 24px;
    color: var(--active-color);
    opacity: 0.5;
}

.spin {
    animation: spin 1s linear infinite;
}

@keyframes spin {
    from { transform: rotate(0deg); }
    to { transform: rotate(360deg); }
}

@media (max-width: 600px) {
    .taxis-grid, .shuttles-grid {
        grid-template-columns: 1fr;
    }
}
</style>
