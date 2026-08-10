<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { supabase } from '@/supabase'
import type { Shuttle } from '@/types'
import { analyticsService } from '@/services/analyticsService'
import { useI18n } from 'vue-i18n'
import LoadingBranded from '@/components/common/LoadingBranded.vue'
import FavoriteButton from '@/components/FavoriteButton.vue'
import DelayedVideoMedia from '@/components/DelayedVideoMedia.vue'
import { useShuttleStore } from '@/stores/shuttle'

const route  = useRoute()
const router = useRouter()
const { t }  = useI18n()

const shuttle  = ref<Shuttle | null>(null)
const cargando = ref(true)
const error    = ref<string | null>(null)
const shuttleStore = useShuttleStore()

onMounted(async () => {
  try {
    const shuttleId = route.params.id as string
    
    // 1. Carga optimista desde el Store (0s de demora para el usuario)
    const cachedShuttle = shuttleStore.shuttles.find(s => s.id === shuttleId)
    if (cachedShuttle) {
      shuttle.value = cachedShuttle
      cargando.value = false // Ya podemos mostrar la UI al instante
    } else {
      cargando.value = true // Si entra directo por URL, mostramos spinner
    }

    // 2. Traer data fresca en background silenciosamente (o si no había caché)
    const { data, error: sbError } = await supabase
      .from('shuttles').select('*').eq('id', shuttleId).single()
      
    if (sbError) throw sbError
    
    // Actualización reactiva invisible
    shuttle.value = data
    
    analyticsService.logEvent({
      event_name: 'view_details',
      entity_type: 'shuttle',
      entity_id: data.id,
      entity_name: data.company_name || `${data.origin}-${data.destination}`
    })
  } catch (e: any) {
    if (!shuttle.value) { // Solo mostramos error si falló y NO teníamos caché
      error.value = t('shuttle.errorLoading')
    }
    console.error('SIBU | Error cargando shuttle:', e)
  } finally {
    cargando.value = false
  }
})

const parsePrice = (val?: number | string | null): string => {
  if (!val) return '0.00'
  const n = typeof val === 'string' ? parseFloat(val) : val
  return Number.isNaN(n) ? '0.00' : n.toFixed(2)
}

const volver = () => {
  const padre = route.meta.padre as string | undefined
  router.push(padre ? { name: padre } : '/transporte/viajes-turisticos')
}

const getTripTypeLabel = (type: string) => {
  if (type === 'one_way')    return t('shuttle.oneWay')
  if (type === 'round_trip') return t('shuttle.roundTrip')
  if (type === 'both')       return t('shuttle.both')
  return type
}
</script>

<template>
  <div class="detalle-page">

    <!-- ── STICKY HEADER ── -->
    <div class="sticky-header">
      <button class="back-btn" @click="volver" :aria-label="t('common.back')">
        <span class="material-icons notranslate" translate="no">arrow_back</span>
      </button>
      <h1 class="header-title">{{ shuttle?.company_name || t('shuttle.detailTitle') }}</h1>
      <FavoriteButton
        v-if="shuttle"
        item-type="shuttle"
        :item-id="shuttle.id"
        :item-name="shuttle.company_name || shuttle.origin + ' - ' + shuttle.destination"
        :item-image="shuttle.image_url || undefined"
      />
    </div>

    <!-- ── LOADING ── -->
    <div v-if="cargando" class="state-center" aria-busy="true">
      <LoadingBranded :message="t('common.loading') || 'Cargando detalle...'" icon="airport_shuttle" />
    </div>

    <!-- ── ERROR ── -->
    <div v-else-if="error" class="state-center" role="alert">
      <span class="material-icons state-icon notranslate" translate="no">error_outline</span>
      <p class="state-msg">{{ error }}</p>
      <button class="btn-back" @click="volver">{{ t('common.back') }}</button>
    </div>

    <!-- ── CONTENT ── -->
    <div v-else-if="shuttle" class="content-wrap">

      <!-- ══ HERO CON OVERLAY DE RUTA ══ -->
      <div class="hero-wrap">
        <DelayedVideoMedia
          :videoUrl="shuttle.video_url"
          :imageUrl="shuttle.image_url"
          type="shuttle"
          :alt="`Imagen de ${shuttle.company_name || 'shuttle'}`"
          imgClass="hero-img"
        />
        <div class="hero-gradient"></div>

        <!-- Vehicle badge — top right -->
        <div class="hero-vehicle-badge" aria-hidden="true">
          <span class="material-icons notranslate" translate="no" style="font-size:0.875rem">directions_bus</span>
          {{ shuttle.vehicle_type }}
        </div>

        <!-- Route overlay — bottom -->
        <div class="hero-route-overlay">
          <span class="hero-origin">{{ shuttle.origin }}</span>
          <span class="material-icons hero-arrow notranslate" translate="no">east</span>
          <span class="hero-dest">{{ shuttle.destination }}</span>
        </div>
      </div>

      <!-- ══ TIMELINE DE RUTA ══ -->
      <div class="section-card">
        <div class="timeline-wrap">

          <!-- Origen -->
          <div class="tl-row">
            <div class="tl-icon-col">
              <div class="tl-dot tl-dot--origin">
                <span class="material-icons notranslate" translate="no" style="font-size:0.875rem;color:#101820">flight_takeoff</span>
              </div>
            </div>
            <div class="tl-info">
              <span class="tl-label">{{ t('shuttle.origin') }}</span>
              <span class="tl-city">{{ shuttle.origin }}</span>
            </div>
          </div>

          <!-- Línea + duración -->
          <div class="tl-row tl-row--mid">
            <div class="tl-icon-col">
              <div class="tl-vline"></div>
            </div>
            <div class="tl-mid-content">
              <span class="tl-duration">
                <span class="material-icons notranslate" translate="no" style="font-size:0.75rem">schedule</span>
                {{ shuttle.estimated_duration }}
              </span>
            </div>
          </div>

          <!-- Destino -->
          <div class="tl-row">
            <div class="tl-icon-col">
              <div class="tl-dot tl-dot--dest">
                <span class="material-icons notranslate" translate="no" style="font-size:0.875rem;color:#fff">flight_land</span>
              </div>
            </div>
            <div class="tl-info">
              <span class="tl-label">{{ t('shuttle.destination') }}</span>
              <span class="tl-city">{{ shuttle.destination }}</span>
            </div>
          </div>

        </div>
      </div>

      <!-- ══ INFO CARD ══ -->
      <div class="section-card">
        <h2 class="info-company">{{ shuttle.company_name }}</h2>
        <p v-if="shuttle.description" class="info-desc">{{ shuttle.description }}</p>

        <dl class="meta-grid">
          <div v-if="shuttle.departure_times" class="meta-item">
            <dt class="meta-label">
              <span class="material-icons notranslate" translate="no" style="font-size:0.875rem">schedule</span>
              {{ t('shuttle.departureTimes') }}
            </dt>
            <dd class="meta-value">{{ shuttle.departure_times }}</dd>
          </div>
          <div class="meta-item">
            <dt class="meta-label">
              <span class="material-icons notranslate" translate="no" style="font-size:0.875rem">swap_horiz</span>
              {{ t('shuttle.tripType') }}
            </dt>
            <dd class="meta-value">{{ getTripTypeLabel(shuttle.trip_type) }}</dd>
          </div>
          <div v-if="shuttle.english_speaking" class="meta-item">
            <dt class="meta-label">
              <span class="material-icons notranslate" translate="no" style="font-size:0.875rem">g_translate</span>
              {{ t('shuttle.languages') }}
            </dt>
            <dd class="meta-value">Español · English</dd>
          </div>
        </dl>
      </div>

      <!-- ══ PRICE CARD PREMIUM ══ -->
      <div class="price-card-premium" aria-label="Precios">
        <div class="price-bg"></div>
        <div class="price-content">
          <div class="price-main">
            <p class="price-card-label">{{ t('shuttle.pricePerPerson') }}</p>
            <div class="price-display">
              <span class="price-currency">$</span>
              <span class="price-amount">{{ parsePrice(shuttle.price_per_person) }}</span>
              <span class="price-per">/ persona</span>
            </div>
          </div>
          <div v-if="shuttle.price_private_trip" class="price-private-chip">
            <span class="private-label">{{ t('shuttle.private') }}</span>
            <span class="private-amount">${{ parsePrice(shuttle.price_private_trip) }}</span>
          </div>
        </div>
      </div>

      <!-- ══ CONTACT CARD ══ -->
      <div class="section-card contact-card">
        <div class="contact-header">
          <h3 class="contact-title">{{ t('shuttle.bookingInfo') }}</h3>
          <p class="contact-sub">{{ t('shuttle.contactOperator') }}</p>
        </div>

        <div class="contact-actions">
          <a
            v-if="shuttle.contact_whatsapp"
            :href="`https://wa.me/${shuttle.contact_whatsapp.replace(/[^0-9]/g, '')}?text=${encodeURIComponent(`Hola, me gustaría información sobre el shuttle de ${shuttle.origin} a ${shuttle.destination}`)}`"
            target="_blank"
            rel="noopener noreferrer"
            class="contact-btn contact-btn--wa"
            :aria-label="`Reservar por WhatsApp con ${shuttle.company_name || 'el operador'}`"
            @click="analyticsService.logEvent({ event_name: 'shuttle_contact', entity_type: 'shuttle', entity_id: shuttle.id, entity_name: shuttle.company_name || 'shuttle', properties: { action: 'whatsapp' } })"
          >
            <span class="material-icons notranslate" translate="no">chat</span>
            {{ t('shuttle.bookWhatsapp') }}
          </a>

          <a
            v-if="shuttle.phone_number"
            :href="`tel:${shuttle.phone_number}`"
            class="contact-btn contact-btn--call"
            :aria-label="`Llamar al operador: ${shuttle.phone_number}`"
            @click="analyticsService.logEvent({ event_name: 'shuttle_contact', entity_type: 'shuttle', entity_id: shuttle.id, entity_name: shuttle.company_name || 'shuttle', properties: { action: 'call' } })"
          >
            <span class="material-icons notranslate" translate="no">phone_in_talk</span>
            {{ t('shuttle.callOperator') }}
          </a>
        </div>
      </div>

    </div>
  </div>
</template>

<style scoped>
/* ── PAGE ── */
.detalle-page {
  min-height: 100dvh;
  background: var(--bg-primary);
  color: var(--text-primary);
  padding-bottom: 2rem;
}

/* ── STICKY HEADER ── */
.sticky-header {
  position: sticky;
  top: 0;
  z-index: 50;
  background: var(--bg-primary);
  border-bottom: 1px solid var(--border-color);
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: max(env(safe-area-inset-top), 12px) 1rem 12px;
  box-shadow: 0 1px 0 var(--border-color);
}

.back-btn {
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  border: none;
  background: transparent;
  cursor: pointer;
  color: var(--text-primary);
  flex-shrink: 0;
  transition: background 0.15s;
}
@media (hover: hover) and (pointer: fine) {
  .back-btn:hover { background: var(--bg-secondary); }
}
.back-btn:focus-visible { outline: 2px solid var(--active-color); outline-offset: 2px; }

.header-title {
  font-size: 1.0625rem;
  font-weight: 800;
  color: var(--text-primary);
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  margin: 0;
  letter-spacing: -0.01em;
}

/* ── STATES ── */
.state-center {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 60vh;
  gap: 1rem;
  text-align: center;
  padding: 2rem;
}
.state-icon { font-size: 3rem; color: #ef4444; opacity: 0.8; }
.state-msg  { font-weight: 600; color: var(--text-secondary); margin: 0; }
.btn-back {
  padding: 0.75rem 1.5rem;
  background: var(--text-primary);
  color: var(--bg-primary);
  border: none;
  border-radius: 99px;
  font-weight: 800;
  cursor: pointer;
  font-family: inherit;
  font-size: 0.9rem;
}

/* ── CONTENT ── */
.content-wrap {
  padding: 1rem;
  display: flex;
  flex-direction: column;
  gap: 1rem;
  max-width: 520px;
  margin: 0 auto;
  animation: fade-up 0.28s ease-out forwards;
}

@keyframes fade-up {
  from { opacity: 0; transform: translateY(10px); }
  to   { opacity: 1; transform: translateY(0); }
}

/* ── HERO ── */
.hero-wrap {
  position: relative;
  width: 100%;
  border-radius: 1.25rem;
  overflow: hidden;
  aspect-ratio: 4/3;
}

.hero-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.hero-gradient {
  position: absolute;
  inset: 0;
  background: linear-gradient(
    to bottom,
    rgba(0,0,0,0.05) 0%,
    rgba(0,0,0,0.1)  35%,
    rgba(0,0,0,0.65) 70%,
    rgba(0,0,0,0.88) 100%
  );
}

.hero-vehicle-badge {
  position: absolute;
  top: 0.875rem;
  right: 0.875rem;
  background: rgba(0,0,0,0.65);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  border: 1px solid rgba(255,255,255,0.18);
  border-radius: 0.625rem;
  padding: 0.3rem 0.75rem;
  color: #fff;
  font-size: 0.75rem;
  font-weight: 700;
  display: flex;
  align-items: center;
  gap: 0.3rem;
}

.hero-route-overlay {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  padding: 1rem 1.125rem;
  display: flex;
  align-items: center;
  gap: 0.625rem;
}

.hero-origin,
.hero-dest {
  font-size: 1.125rem;
  font-weight: 900;
  color: #fff;
  letter-spacing: -0.02em;
  text-shadow: 0 2px 10px rgba(0,0,0,0.6);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  max-width: 42%;
}
.hero-dest { opacity: 0.85; }
.hero-arrow {
  color: var(--active-color);
  font-size: 1.375rem !important;
  flex-shrink: 0;
  text-shadow: none;
}

/* ── SECTION CARD ── */
.section-card {
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 1.25rem;
  padding: 1.25rem;
}

/* ── TIMELINE ── */
.timeline-wrap { display: flex; flex-direction: column; }

.tl-row {
  display: flex;
  align-items: center;
  gap: 1rem;
}
.tl-row--mid {
  align-items: stretch;
  min-height: 52px;
}

.tl-icon-col {
  display: flex;
  flex-direction: column;
  align-items: center;
  flex-shrink: 0;
  width: 36px;
}

.tl-dot {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.tl-dot--origin {
  background: var(--active-color);
  box-shadow: 0 0 0 4px rgba(254,231,21,0.18);
}
.tl-dot--dest {
  background: var(--text-secondary);
}

.tl-vline {
  width: 2px;
  flex: 1;
  background: repeating-linear-gradient(
    180deg,
    var(--border-color) 0px,
    var(--border-color) 5px,
    transparent 5px,
    transparent 10px
  );
  margin: 4px 0;
  align-self: stretch;
}

.tl-info {
  display: flex;
  flex-direction: column;
  gap: 2px;
  flex: 1;
}
.tl-mid-content {
  flex: 1;
  display: flex;
  align-items: center;
  padding: 4px 0;
}

.tl-label {
  font-size: 0.6875rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.08em;
  color: var(--text-secondary);
}
.tl-city {
  font-size: 1.125rem;
  font-weight: 800;
  color: var(--text-primary);
  letter-spacing: -0.015em;
}
.tl-duration {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  background: var(--bg-primary);
  border: 1px solid var(--border-color);
  border-radius: 99px;
  padding: 4px 12px;
  font-size: 0.75rem;
  font-weight: 700;
  color: var(--text-secondary);
}

/* ── INFO CARD ── */
.info-company {
  font-size: 1.25rem;
  font-weight: 900;
  color: var(--text-primary);
  margin: 0 0 0.5rem;
  letter-spacing: -0.02em;
}
.info-desc {
  font-size: 0.9rem;
  line-height: 1.65;
  color: var(--text-secondary);
  margin: 0 0 1.25rem;
  white-space: pre-wrap;
}

.meta-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 0.875rem;
  padding-top: 1.125rem;
  border-top: 1px solid var(--border-color);
}
.meta-item { display: flex; flex-direction: column; gap: 0.375rem; }
.meta-label {
  font-size: 0.6875rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-secondary);
  display: flex;
  align-items: center;
  gap: 0.25rem;
}
.meta-value {
  font-weight: 700;
  color: var(--text-primary);
  background: var(--bg-primary);
  padding: 0.5rem 0.75rem;
  border-radius: 0.625rem;
  font-size: 0.875rem;
  text-align: center;
  border: 1px solid var(--border-color);
}

/* ── PRICE CARD PREMIUM ── */
.price-card-premium {
  position: relative;
  border-radius: 1.25rem;
  overflow: hidden;
  padding: 1.5rem;
  border: 1px solid rgba(254,231,21,0.2);
}

.price-bg {
  position: absolute;
  inset: 0;
  background: linear-gradient(135deg, #1a1500 0%, #0d0d0d 55%, #191200 100%);
  z-index: 0;
}
.price-bg::after {
  content: '';
  position: absolute;
  inset: 0;
  background: radial-gradient(ellipse at 15% 85%, rgba(254,231,21,0.14) 0%, transparent 55%);
}

.price-content {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 1rem;
}

.price-main { display: flex; flex-direction: column; }
.price-card-label {
  font-size: 0.6875rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.1em;
  color: rgba(254,231,21,0.6);
  margin: 0 0 0.375rem;
}
.price-display {
  display: flex;
  align-items: baseline;
  gap: 0.25rem;
}
.price-currency {
  font-size: 1.25rem;
  font-weight: 700;
  color: rgba(254,231,21,0.55);
  line-height: 1;
}
.price-amount {
  font-size: 3rem;
  font-weight: 900;
  color: #fee715;
  letter-spacing: -0.04em;
  line-height: 1;
}
.price-per {
  font-size: 0.6875rem;
  font-weight: 700;
  color: rgba(254,231,21,0.45);
  align-self: flex-end;
  padding-bottom: 5px;
}

.price-private-chip {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 3px;
  padding: 0.75rem 1rem;
  background: rgba(255,255,255,0.06);
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: 0.875rem;
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  flex-shrink: 0;
}
.private-label {
  font-size: 0.5rem;
  font-weight: 900;
  letter-spacing: 0.14em;
  text-transform: uppercase;
  color: rgba(255,255,255,0.45);
}
.private-amount {
  font-size: 1.125rem;
  font-weight: 900;
  color: #fff;
  letter-spacing: -0.01em;
}

/* ── CONTACT ── */
.contact-card { }
.contact-header { margin-bottom: 1.125rem; }
.contact-title {
  font-size: 1.0625rem;
  font-weight: 900;
  color: var(--text-primary);
  margin: 0 0 0.25rem;
  letter-spacing: -0.01em;
}
.contact-sub {
  font-size: 0.8125rem;
  color: var(--text-secondary);
  margin: 0;
}

.contact-actions { display: flex; flex-direction: column; gap: 0.75rem; }

.contact-btn {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 0.625rem;
  padding: 0.9rem;
  border-radius: 0.875rem;
  font-weight: 800;
  font-size: 0.9375rem;
  text-decoration: none;
  transition: opacity 150ms ease, transform 150ms var(--ease-out);
  min-height: 52px;
  font-family: inherit;
}
.contact-btn:active { transform: scale(0.97); }
.contact-btn:focus-visible { outline: 2px solid var(--active-color); outline-offset: 2px; }

.contact-btn--wa   { background: #25D366; color: #fff; }
.contact-btn--call {
  background: var(--bg-primary);
  color: var(--text-primary);
  border: 1px solid var(--border-color);
}
@media (hover: hover) and (pointer: fine) {
  .contact-btn--wa:hover { opacity: 0.92; }
  .contact-btn--call:hover { background: var(--bg-secondary); }
}

@media (prefers-reduced-motion: reduce) {
  .content-wrap { animation: none; }
  .contact-btn, .back-btn { transition: none; }
}
</style>
