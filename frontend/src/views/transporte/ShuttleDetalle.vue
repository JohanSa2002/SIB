<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { supabase } from '@/supabase'
import type { Shuttle } from '@/types'
import AppImage from '@/components/AppImage.vue'
import { analyticsService } from '@/services/analyticsService'
import { useI18n } from 'vue-i18n'
import LoadingBranded from '@/components/common/LoadingBranded.vue'
import FavoriteButton from '@/components/FavoriteButton.vue'

const route = useRoute()
const router = useRouter()
const { t } = useI18n()
const shuttle = ref<Shuttle | null>(null)
const cargando = ref(true)
const error = ref<string | null>(null)

onMounted(async () => {
  try {
    cargando.value = true
    const shuttleId = route.params.id as string

    // Fetch directly from Supabase to ensure deep links always work
    const { data, error: sbError } = await supabase
      .from('shuttles')
      .select('*')
      .eq('id', shuttleId)
      .single()

    if (sbError) throw sbError
    shuttle.value = data

    // Log view event
    analyticsService.logEvent({
      event_name: 'view_details',
      entity_type: 'shuttle',
      entity_id: data.id,
      entity_name: data.company_name || `${data.origin}-${data.destination}`
    })
  } catch (e: any) {
    error.value = t('shuttle.errorLoading')
    console.error('SIBU | Error cargando shuttle:', e)
  } finally {
    cargando.value = false
  }
})

const parsePrice = (priceVal?: number | string | null): string => {
  if (!priceVal) return '0.00'
  const num = typeof priceVal === 'string' ? parseFloat(priceVal) : priceVal
  return Number.isNaN(num) ? '0.00' : num.toFixed(2)
}

const volver = () => {
  const rutaPadre = route.meta.padre as string | undefined
  if (rutaPadre) {
    router.push({ name: rutaPadre })
  } else {
    router.push('/transporte/viajes-turisticos')
  }
}

const getTripTypeLabel = (type: string) => {
  if (type === 'one_way') return t('shuttle.oneWay')
  if (type === 'round_trip') return t('shuttle.roundTrip')
  if (type === 'both') return t('shuttle.both')
  return type
}
</script>

<template>
  <div class="shuttle-detalle bg-[var(--bg-primary)] pb-24 min-h-dvh relative">
    <!-- Sticky header -->
    <div
      class="sticky top-0 z-50 bg-[var(--bg-primary)] border-b border-[var(--border-color)] flex items-center gap-3 px-4 shadow-sm"
      style="padding-top: max(env(safe-area-inset-top), 12px); padding-bottom: 12px;"
    >
      <button
        @click="volver"
        class="back-btn"
        :aria-label="t('common.back')"
      >
        <span class="material-icons notranslate" translate="no" aria-hidden="true">arrow_back</span>
      </button>
      <h1 class="font-bold text-[var(--text-primary)] text-lg truncate flex-1">
        {{ shuttle?.company_name || t('shuttle.detailTitle') }}
      </h1>
      <FavoriteButton
        v-if="shuttle"
        item-type="shuttle"
        :item-id="shuttle.id"
        :item-name="shuttle.company_name || shuttle.origin + ' - ' + shuttle.destination"
        :item-image="shuttle.image_url || undefined"
      />
    </div>

    <!-- Loading -->
    <div v-if="cargando" class="flex flex-col justify-center items-center h-64 gap-3 w-full" aria-busy="true">
      <LoadingBranded :message="t('common.loading') || 'Cargando detalle...'" icon="airport_shuttle" />
    </div>

    <!-- Error -->
    <div v-else-if="error" class="flex flex-col items-center justify-center h-64 px-6 text-center" role="alert">
      <span class="material-icons text-red-500 text-5xl mb-3 notranslate" translate="no" aria-hidden="true">error_outline</span>
      <p class="text-red-500 font-medium">{{ error }}</p>
      <button
        @click="volver"
        class="mt-6 px-6 py-3 bg-[var(--text-primary)] text-[var(--bg-primary)] font-bold rounded-full shadow hover:opacity-90 transition active:scale-95 min-h-[44px]"
      >
        {{ t('common.back') }}
      </button>
    </div>

    <!-- Content -->
    <div v-else-if="shuttle" class="px-4 py-4 space-y-4 max-w-lg mx-auto animate-fade-in">

      <!-- Hero image -->
      <div
        v-if="shuttle.image_url"
        class="relative w-full rounded-2xl overflow-hidden shadow-sm"
        style="aspect-ratio: 16/9;"
      >
        <AppImage
          :src="shuttle.image_url"
          type="shuttle"
          :alt="`Imagen de ${shuttle.company_name || 'shuttle'}`"
          imgClass="w-full h-full object-cover"
        />
        <div
          class="absolute bottom-3 left-3 bg-[var(--bg-primary)]/90 backdrop-blur-sm px-3 py-1 rounded-full text-sm font-bold shadow-sm flex items-center gap-1"
          aria-hidden="true"
        >
          <span class="material-icons text-sm notranslate" style="color: var(--active-color)" translate="no">directions_bus</span>
          {{ shuttle.vehicle_type }}
        </div>
      </div>

      <!-- Route card -->
      <div
        class="bg-[var(--bg-secondary)] rounded-2xl p-5 shadow-sm space-y-3 border border-[var(--border-color)]"
        :aria-label="`Ruta de ${shuttle.origin} a ${shuttle.destination}`"
      >
        <div class="flex items-center justify-between">
          <div class="flex flex-col flex-1">
            <span class="route-sublabel">{{ t('shuttle.origin') }}</span>
            <span class="route-city">{{ shuttle.origin }}</span>
          </div>

          <div class="flex flex-col items-center px-4 shrink-0" aria-hidden="true">
            <span class="route-duration">{{ shuttle.estimated_duration }}</span>
            <div class="route-line relative my-1">
              <span class="material-icons route-arrow notranslate" translate="no">east</span>
            </div>
          </div>

          <div class="flex flex-col flex-1 text-right">
            <span class="route-sublabel">{{ t('shuttle.destination') }}</span>
            <span class="route-city">{{ shuttle.destination }}</span>
          </div>
        </div>
      </div>

      <!-- Info card -->
      <div class="bg-[var(--bg-secondary)] rounded-2xl p-5 shadow-sm space-y-4 border border-[var(--border-color)]">
        <div>
          <h2 class="text-xl font-bold text-[var(--text-primary)]">{{ shuttle.company_name }}</h2>
          <p
            v-if="shuttle.description"
            class="text-[var(--text-secondary)] text-sm mt-1 leading-relaxed"
            style="white-space: pre-wrap;"
          >{{ shuttle.description }}</p>
        </div>

        <dl class="grid grid-cols-2 gap-4 pt-4 border-t border-[var(--border-color)]">
          <div class="flex flex-col gap-1">
            <dt class="info-label">
              <span class="material-icons text-sm notranslate" translate="no" aria-hidden="true">schedule</span>
              {{ t('shuttle.departureTimes') }}
            </dt>
            <dd class="info-value">{{ shuttle.departure_times }}</dd>
          </div>
          <div class="flex flex-col gap-1">
            <dt class="info-label">
              <span class="material-icons text-sm notranslate" translate="no" aria-hidden="true">swap_horiz</span>
              {{ t('shuttle.tripType') }}
            </dt>
            <dd class="info-value">{{ getTripTypeLabel(shuttle.trip_type) }}</dd>
          </div>
          <div v-if="shuttle.english_speaking" class="flex flex-col gap-1">
            <dt class="info-label">
              <span class="material-icons text-sm notranslate" translate="no" aria-hidden="true">g_translate</span>
              {{ t('shuttle.languages') }}
            </dt>
            <dd class="info-value">Español · English</dd>
          </div>
        </dl>
      </div>

      <!-- Price card -->
      <div
        class="rounded-2xl p-6 shadow-sm flex items-center justify-between"
        style="background-color: var(--active-color); color: #101820;"
        aria-label="Precios"
      >
        <div class="text-left">
          <p class="text-sm font-semibold opacity-90 mb-1">{{ t('shuttle.pricePerPerson') }}</p>
          <div class="flex items-baseline gap-1">
            <span class="text-lg font-bold opacity-70" aria-hidden="true">$</span>
            <span class="text-4xl font-black tracking-tight">{{ parsePrice(shuttle.price_per_person) }}</span>
          </div>
        </div>
        <div
          v-if="shuttle.price_private_trip"
          class="p-3 rounded-xl bg-black/10 backdrop-blur-sm"
        >
          <span class="text-xs font-bold uppercase tracking-wider opacity-90 block mb-1">{{ t('shuttle.private') }}</span>
          <span class="font-black text-lg">${{ parsePrice(shuttle.price_private_trip) }}</span>
        </div>
      </div>

      <!-- Contact card -->
      <div class="bg-[var(--bg-secondary)] rounded-2xl p-5 shadow-sm space-y-4 border border-[var(--border-color)] mb-8">
        <div>
          <h3 class="font-bold text-[var(--text-primary)] text-lg">{{ t('shuttle.bookingInfo') }}</h3>
          <p class="text-sm text-[var(--text-secondary)] mt-1">{{ t('shuttle.contactOperator') }}</p>
        </div>

        <div class="flex flex-col gap-3">
          <a
            v-if="shuttle.contact_whatsapp"
            :href="`https://wa.me/${shuttle.contact_whatsapp.replace(/[^0-9]/g, '')}?text=${encodeURIComponent(`Hola, me gustaría información sobre el shuttle de ${shuttle.origin} a ${shuttle.destination}`)}`"
            target="_blank"
            rel="noopener noreferrer"
            class="contact-btn contact-btn--whatsapp"
            :aria-label="`Reservar por WhatsApp con ${shuttle.company_name || 'el operador'}`"
            @click="analyticsService.logEvent({ event_name: 'shuttle_contact', entity_type: 'shuttle', entity_id: shuttle.id, entity_name: shuttle.company_name || 'shuttle', properties: { action: 'whatsapp' } })"
          >
            <span class="material-icons notranslate" translate="no" aria-hidden="true">chat</span>
            {{ t('shuttle.bookWhatsapp') }}
          </a>

          <a
            v-if="shuttle.phone_number"
            :href="`tel:${shuttle.phone_number}`"
            class="contact-btn contact-btn--call"
            :aria-label="`Llamar al operador: ${shuttle.phone_number}`"
            @click="analyticsService.logEvent({ event_name: 'shuttle_contact', entity_type: 'shuttle', entity_id: shuttle.id, entity_name: shuttle.company_name || 'shuttle', properties: { action: 'call' } })"
          >
            <span class="material-icons notranslate" translate="no" aria-hidden="true">phone_in_talk</span>
            {{ t('shuttle.callOperator') }}
          </a>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.animate-fade-in {
  animation: fadeIn 0.25s ease-out forwards;
}

@keyframes fadeIn {
  from { opacity: 0; transform: translateY(8px); }
  to { opacity: 1; transform: translateY(0); }
}

@media (prefers-reduced-motion: reduce) {
  .animate-fade-in {
    animation: none;
  }
}

/* Back button */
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
  transition: background 0.15s ease;
  flex-shrink: 0;
}

.back-btn:hover {
  background: var(--bg-secondary);
}

.back-btn:focus-visible {
  outline: 2px solid var(--active-color);
  outline-offset: 2px;
}

/* Route card */
.route-sublabel {
  font-size: 0.75rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-secondary);
  margin-bottom: 0.25rem;
}

.route-city {
  font-weight: 800;
  color: var(--text-primary);
  font-size: 1rem;
  line-height: 1.25;
  word-break: break-words;
}

.route-duration {
  font-size: 0.75rem;
  font-weight: 700;
  color: var(--text-secondary);
  margin-bottom: 0.25rem;
}

.route-line {
  width: 64px;
  border-top: 2px dashed var(--border-color);
}

.route-arrow {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  color: var(--text-secondary);
  background: var(--bg-secondary);
  padding: 0 4px;
  font-size: 0.875rem;
}

/* Info labels */
.info-label {
  font-size: 0.75rem;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  font-weight: 700;
  color: var(--text-secondary);
  display: flex;
  align-items: center;
  gap: 0.25rem;
}

.info-value {
  font-weight: 600;
  color: var(--text-primary);
  background: var(--bg-primary);
  padding: 0.5rem 0.75rem;
  border-radius: 0.625rem;
  font-size: 0.875rem;
  text-align: center;
  border: 1px solid var(--border-color);
}

/* Contact buttons */
.contact-btn {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 0.625rem;
  padding: 0.875rem;
  border-radius: 0.875rem;
  font-weight: 700;
  font-size: 0.9375rem;
  text-decoration: none;
  transition: opacity 0.15s ease, transform 0.15s ease;
  min-height: 52px;
}

.contact-btn:active {
  transform: scale(0.97);
}

.contact-btn:focus-visible {
  outline: 2px solid var(--active-color);
  outline-offset: 2px;
}

.contact-btn--whatsapp {
  background: #25D366;
  color: #fff;
}

.contact-btn--whatsapp:hover {
  opacity: 0.92;
}

.contact-btn--call {
  background: var(--bg-primary);
  color: var(--text-primary);
  border: 1px solid var(--border-color);
}

.contact-btn--call:hover {
  background: var(--bg-secondary);
}

@media (prefers-reduced-motion: reduce) {
  .contact-btn, .back-btn {
    transition: none;
  }
}
</style>
