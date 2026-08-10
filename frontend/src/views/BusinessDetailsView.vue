<script setup lang="ts">
import { ref, onMounted, computed, onUnmounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { businessService } from '@/services/businessService'
import { couponsService } from '@/services/couponsService'
import type { Business, Coupon } from '@/types'
import FavoriteButton from '@/components/FavoriteButton.vue'
import AppImage from '@/components/AppImage.vue'
import { analyticsService } from '@/services/analyticsService'
import LoadingBranded from '@/components/common/LoadingBranded.vue'
import DelayedVideoMedia from '@/components/DelayedVideoMedia.vue'

import { useI18n } from 'vue-i18n'

const { t, locale } = useI18n()
const route = useRoute()
const router = useRouter()
const business = ref<Business | null>(null)
const parentBusiness = ref<Business | null>(null)
const relatedActivities = ref<Business[]>([])
const coupons = ref<Coupon[]>([])
const isLoading = ref(true)
const fetchError = ref(false)
const carouselIndex = ref(0)

const bizName = computed(() =>
  (locale.value === 'en' && business.value?.name_en) ? business.value.name_en : (business.value?.name ?? '')
)
const bizDescription = computed(() =>
  (locale.value === 'en' && business.value?.description_en) ? business.value.description_en : (business.value?.description ?? null)
)
const bizSupplierDescription = computed(() =>
  (locale.value === 'en' && business.value?.supplier_description_en) ? business.value.supplier_description_en : (business.value?.supplier_description ?? null)
)

// Gallery: mezcla imagen principal + gallery_images
const galleryImages = computed(() => {
  if (!business.value) return []
  const imgs: string[] = []
  if (business.value.gallery_images?.length) imgs.push(...business.value.gallery_images)
  return imgs
})


async function fetchData() {
  const id = route.params.id as string
  if (!id) return
  isLoading.value = true
  fetchError.value = false
  business.value = null
  parentBusiness.value = null
  relatedActivities.value = []
  coupons.value = []
  carouselIndex.value = 0
  window.scrollTo({ top: 0, behavior: 'instant' })
  try {
    const [bizData, allCoupons] = await Promise.all([
      businessService.getBusiness(id),
      couponsService.getAllCoupons({ active_only: true })
    ])
    business.value = bizData
    coupons.value = allCoupons.filter(c => c.business_id === id)

    if (bizData.record_type === 'activity' && bizData.parent_business_id) {
      parentBusiness.value = await businessService.getBusiness(bizData.parent_business_id)
    } else if (bizData.record_type === 'business') {
      relatedActivities.value = await businessService.getActivitiesByBusiness(id)
    }

    startCarouselTimer()
    analyticsService.logEvent({
      event_name: 'view_details',
      entity_type: 'business',
      entity_id: bizData.id,
      entity_name: bizData.name,
      properties: { business_id: id }
    })
  } catch (e) {
    console.error('Failed to load business details', e)
    fetchError.value = true
  } finally {
    isLoading.value = false
  }
}

onMounted(fetchData)
watch(() => route.params.id, (newId, oldId) => { if (newId && newId !== oldId) fetchData() })

const goBack = () => router.back()

function openMaps() {
  if (!business.value) return
  analyticsService.logEvent({ event_name: 'location_click', entity_type: 'business', entity_id: business.value.id, entity_name: business.value.name })
  if (business.value.latitude && business.value.longitude) {
    window.open(`https://www.google.com/maps/dir/?api=1&destination=${business.value.latitude},${business.value.longitude}`, '_blank')
  } else if (business.value.address) {
    window.open(`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(business.value.address + ' ' + (business.value.area || ''))}`, '_blank')
  }
}

function callPhone() {
  if (business.value?.phone) {
    analyticsService.logEvent({ event_name: 'contact_click', entity_type: 'business', entity_id: business.value.id, entity_name: business.value.name, properties: { channel: 'phone' } })
    window.location.href = `tel:${business.value.phone}`
  }
}

function openWhatsApp() {
  if (!business.value?.whatsapp) return
  const num = business.value.whatsapp.replace(/\D/g, '')
  analyticsService.logEvent({ event_name: 'social_click', entity_type: 'business', entity_id: business.value.id, entity_name: business.value.name, properties: { platform: 'whatsapp' } })
  window.open(`https://wa.me/${num}`, '_blank')
}

function openInstagram() {
  if (!business.value?.instagram) return
  const handle = business.value.instagram.replace('@', '')
  analyticsService.logEvent({ event_name: 'social_click', entity_type: 'business', entity_id: business.value.id, entity_name: business.value.name, properties: { platform: 'instagram' } })
  window.open(`https://instagram.com/${handle}`, '_blank')
}

function openFacebook() {
  if (!business.value?.facebook) return
  analyticsService.logEvent({ event_name: 'social_click', entity_type: 'business', entity_id: business.value.id, entity_name: business.value.name, properties: { platform: 'facebook' } })
  const fb = business.value.facebook
  window.open(fb.startsWith('http') ? fb : `https://facebook.com/${fb}`, '_blank')
}

let carouselTimer: number | ReturnType<typeof setInterval> | null = null

function startCarouselTimer() {
  stopCarouselTimer()
  const motionOk = !window.matchMedia('(prefers-reduced-motion: reduce)').matches
  if (galleryImages.value.length > 1 && motionOk) {
    carouselTimer = setInterval(() => {
      carouselIndex.value = (carouselIndex.value + 1) % galleryImages.value.length
    }, 4000)
  }
}

function stopCarouselTimer() {
  if (carouselTimer !== null) {
    clearInterval(carouselTimer as any)
    carouselTimer = null
  }
}

function prevSlide() {
  carouselIndex.value = (carouselIndex.value - 1 + galleryImages.value.length) % galleryImages.value.length
  startCarouselTimer()
}

function nextSlide() {
  carouselIndex.value = (carouselIndex.value + 1) % galleryImages.value.length
  startCarouselTimer()
}

function setSlide(idx: number) {
  carouselIndex.value = idx
  startCarouselTimer()
}

onUnmounted(() => {
  stopCarouselTimer()
})

// Quick info pills computed
const quickInfoPills = computed(() => {
  if (!business.value) return []
  const pills = []
  if (business.value.activity_type === 'weekly' && business.value.recurrence_day != null) {
    const days = ['Domingo','Lunes','Martes','Miércoles','Jueves','Viernes','Sábado']
    pills.push({ icon: 'event_repeat', text: `Todos los ${days[business.value.recurrence_day]}` })
  } else if (business.value.start_date) {
    const fmt = (d: string) => { const [,m,day] = d.split('-'); return `${day}/${m}` }
    const dateText = (!business.value.end_date || business.value.end_date === business.value.start_date)
      ? fmt(business.value.start_date)
      : `${fmt(business.value.start_date)} – ${fmt(business.value.end_date!)}`
    pills.push({ icon: 'event', text: dateText })
  }
  if (business.value.start_time) {
    const fmtT = (t: string) => { const [h = '0', m = '0'] = t.split(':'); const hr = parseInt(h); return `${hr%12||12}:${m}${hr>=12?'pm':'am'}` }
    const timeText = business.value.end_time
      ? `${fmtT(business.value.start_time!)} – ${fmtT(business.value.end_time!)}`
      : fmtT(business.value.start_time!)
    pills.push({ icon: 'schedule', text: timeText })
  }
  if (business.value.area)     pills.push({ icon: 'location_on', text: business.value.area })
  if (business.value.schedule) pills.push({ icon: 'schedule',    text: business.value.schedule })
  if (business.value.phone)    pills.push({ icon: 'phone',       text: business.value.phone, href: `tel:${business.value.phone}` })
  if (business.value.website)  pills.push({ icon: 'language',    text: t('business.website'), href: business.value.website })
  return pills
})

const parentBizName = computed(() =>
  (locale.value === 'en' && parentBusiness.value?.name_en) ? parentBusiness.value.name_en : (parentBusiness.value?.name ?? '')
)

// Social networks available
const hasSocials = computed(() =>
  !!(business.value?.whatsapp || business.value?.instagram || business.value?.facebook || business.value?.latitude || business.value?.supplier_name || business.value?.supplier_description)
)

// Activities get a dedicated WhatsApp/call contact card (like tourist shuttles),
// with a prefilled message so the business knows the lead came from SIB.
const isActivity = computed(() => business.value?.record_type === 'activity')

const activityWaMessage = computed(() =>
  t('business.activityWaMessage', { name: bizName.value })
)

const activityWaHref = computed(() => {
  if (!business.value?.whatsapp) return ''
  const num = business.value.whatsapp.replace(/\D/g, '')
  return `https://wa.me/${num}?text=${encodeURIComponent(activityWaMessage.value)}`
})

function logActivityContact(action: 'whatsapp' | 'call') {
  if (!business.value) return
  analyticsService.logEvent({
    event_name: 'activity_contact',
    entity_type: 'business',
    entity_id: business.value.id,
    entity_name: business.value.name,
    properties: { action }
  })
}

// ── Category identity system
const CATEGORY_THEME: Record<string, { color: string; rgb: string; tagline: string; icon: string; textColor: string }> = {
  'Turismo':            { color: '#38bdf8', rgb: '56,189,248',  tagline: 'Explora lo auténtico',    icon: 'landscape',        textColor: '#0c1a24' },
  'Aventura':           { color: '#fb923c', rgb: '251,146,60',  tagline: 'Vive la adrenalina',      icon: 'terrain',          textColor: '#1c0a00' },
  'Gastronomía':        { color: '#fb7185', rgb: '251,113,133', tagline: 'Sabores que enamoran',    icon: 'restaurant',       textColor: '#1c0409' },
  'Cultura':            { color: '#c084fc', rgb: '192,132,252', tagline: 'Arte, historia y vida',   icon: 'theater_comedy',   textColor: '#0f0a1a' },
  'Bienestar':          { color: '#34d399', rgb: '52,211,153',  tagline: 'Encuentra tu equilibrio', icon: 'self_improvement', textColor: '#011a10' },
  'Naturaleza':         { color: '#4ade80', rgb: '74,222,128',  tagline: 'Conéctate con la tierra', icon: 'park',             textColor: '#011a06' },
  'Actividades de Hoy': { color: '#fcd34d', rgb: '252,211,77', tagline: 'El plan de hoy',          icon: 'today',            textColor: '#1a1200' },
  'Restaurante':        { color: '#f97316', rgb: '249,115,22',  tagline: 'Sabor y buen ambiente',   icon: 'restaurant',       textColor: '#1c0800' },
  'Hotel':              { color: '#60a5fa', rgb: '96,165,250',  tagline: 'Tu hogar lejos de casa',  icon: 'hotel',            textColor: '#071428' },
  'Café':               { color: '#d97706', rgb: '217,119,6',   tagline: 'El ritual del buen café', icon: 'local_cafe',       textColor: '#1a1000' },
  'Comercio':           { color: '#a3e635', rgb: '163,230,53',  tagline: 'Descubre lo local',       icon: 'store',            textColor: '#0a1400' },
  'Bebidas':            { color: '#818cf8', rgb: '129,140,248', tagline: 'El sabor de la noche',    icon: 'local_bar',        textColor: '#08081a' },
}

const catTheme = computed(() => {
  const cat = business.value?.category ?? ''
  return CATEGORY_THEME[cat] ?? { color: '#fee715', rgb: '254,231,21', tagline: '', icon: 'place', textColor: '#101820' }
})

const catStyle = computed(() => ({
  '--cat-color':    catTheme.value.color,
  '--cat-rgb':      catTheme.value.rgb,
  '--cat-text':     catTheme.value.textColor,
}))
</script>

<template>
  <!-- ── LOADING ── -->
  <div v-if="isLoading" class="state-full">
    <LoadingBranded :message="t('business.loading')" icon="storefront" />
  </div>

  <!-- ── ERROR ── -->
  <div v-else-if="fetchError" class="state-full">
    <span class="material-icons state-icon notranslate" translate="no">wifi_off</span>
    <h3 class="state-title">{{ t('business.offlineTitle') }}</h3>
    <p class="state-sub">{{ t('business.offlineDesc') }}</p>
    <button class="btn-retry" @click="fetchData">
      <span class="material-icons notranslate" translate="no">refresh</span>
      {{ t('common.retry') }}
    </button>
  </div>

  <!-- ── NOT FOUND ── -->
  <div v-else-if="!business && !isLoading" class="state-full">
    <span class="material-icons state-icon notranslate" translate="no">storefront</span>
    <h3 class="state-title">{{ t('business.notFound') }}</h3>
    <p class="state-sub">{{ t('business.notFoundDesc') }}</p>
    <button class="btn-retry" @click="router.back()">
      <span class="material-icons notranslate" translate="no">arrow_back</span>
      {{ t('common.back') }}
    </button>
  </div>

  <!-- ── MAIN CONTENT ── -->
  <div v-else-if="business" class="biz-page" :style="catStyle">

    <!-- ══════════════════════════════════════════ -->
    <!-- SECTION 1 · HERO                          -->
    <!-- ══════════════════════════════════════════ -->
    <section class="hero">
      <DelayedVideoMedia
        :videoUrl="business.video_url"
        :imageUrl="business.image_url"
        type="business"
        :alt="business.name"
        imgClass="hero-img"
      />
      <!-- Gradient overlay — tinted with category color -->
      <div class="hero-gradient" :style="{
        background: `linear-gradient(to bottom,
          rgba(0,0,0,0.15) 0%,
          rgba(${catTheme.rgb},0.12) 35%,
          rgba(0,0,0,0.72) 75%,
          rgba(0,0,0,0.92) 100%)`
      }"></div>

      <!-- Top controls -->
      <button class="hero-btn hero-back" @click="goBack" :aria-label="t('common.back')">
        <span class="material-icons notranslate" translate="no">arrow_back</span>
      </button>
      <div class="hero-fav">
        <FavoriteButton
          item-type="business"
          :item-id="business.id"
          :item-name="business.name"
          :item-image="business.image_url || undefined"
        />
      </div>

      <!-- Centered name + badge -->
      <div class="hero-body">
        <span class="hero-cat" :style="{ background: catTheme.color, color: catTheme.textColor }">
          <span class="material-icons hero-cat-icon notranslate" translate="no">{{ catTheme.icon }}</span>
          {{ business.category }}
        </span>
        <h1 class="hero-name">{{ bizName }}</h1>
        <p v-if="catTheme.tagline" class="hero-tagline">{{ catTheme.tagline }}</p>
      </div>

      <!-- Gold rule at bottom -->
      <div class="hero-rule"></div>
    </section>

    <!-- ══════════════════════════════════════════ -->
    <!-- SECTION 2 · ACTIVITY DETAILS (ABOUT)      -->
    <!-- ══════════════════════════════════════════ -->
    <section v-if="bizDescription || quickInfoPills.length" class="biz-section">
      <div v-if="bizDescription" class="section-header section-header--tight">
        <span class="section-accent"></span>
        <h2 class="section-title">{{ t('business.about') }}</h2>
      </div>
      <p v-if="bizDescription" class="about-text about-text--main">{{ bizDescription }}</p>

      <!-- QUICK INFO PILLS -->
      <div v-if="quickInfoPills.length" class="pills-scroll-wrap pills-scroll-wrap--flush">
        <div class="pills-row pills-row--wrap">
          <a
            v-for="(pill, i) in quickInfoPills"
            :key="i"
            class="pill"
            :href="pill.href || undefined"
            :target="pill.href ? '_blank' : undefined"
            :rel="pill.href ? 'noopener noreferrer' : undefined"
          >
            <span class="material-icons pill-icon notranslate" translate="no">{{ pill.icon }}</span>
            <span class="pill-text">{{ pill.text }}</span>
          </a>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════ -->
    <!-- SECTION · NEGOCIO RELACIONADO (actividad) -->
    <!-- ══════════════════════════════════════════ -->
    <section v-if="parentBusiness" class="biz-section">
      <div class="section-header section-header--tight">
        <span class="section-accent"></span>
        <h2 class="section-title">{{ t('business.relatedBusiness') }}</h2>
      </div>
      <button class="parent-biz-card" @click="router.push(`/business/${parentBusiness.id}`)">
        <AppImage
          :src="parentBusiness.image_url"
          type="business"
          :alt="parentBizName"
          wrapperClass="parent-biz-card__img"
        />
        <div class="parent-biz-card__info">
          <p class="parent-biz-card__name">{{ parentBizName }}</p>
          <p v-if="parentBusiness.category" class="parent-biz-card__cat">{{ parentBusiness.category }}</p>
          <p v-if="parentBusiness.area" class="parent-biz-card__area">
            <span class="material-icons notranslate" translate="no" style="font-size:0.85rem;vertical-align:-2px">location_on</span>
            {{ parentBusiness.area }}
          </p>
        </div>
        <span class="material-icons parent-biz-card__arrow notranslate" translate="no">chevron_right</span>
      </button>
    </section>

    <!-- ══════════════════════════════════════════ -->
    <!-- SECTION 3 · IMAGE CAROUSEL                -->
    <!-- ══════════════════════════════════════════ -->
    <section v-if="galleryImages.length > 0" class="biz-section">
      <div class="section-header">
        <span class="section-accent"></span>
        <h2 class="section-title">{{ t('business.gallery') }}</h2>
      </div>

      <div class="carousel-wrap">
        <!-- Slides -->
        <div class="carousel-track" aria-live="polite" aria-atomic="true">
          <div
            v-for="(img, idx) in galleryImages"
            :key="idx"
            class="carousel-slide"
            :class="{ 'slide-active': idx === carouselIndex, 'slide-prev': idx < carouselIndex, 'slide-next': idx > carouselIndex }"
          >
            <AppImage
              :src="img"
              type="business"
              :alt="`Foto ${idx + 1} de ${business.name}`"
              imgClass="carousel-img"
            />
          </div>
        </div>

        <!-- Nav arrows (only if >1 image) -->
        <template v-if="galleryImages.length > 1">
          <button class="car-arrow car-arrow-left" @click="prevSlide" :aria-label="t('business.previous')">
            <span class="material-icons notranslate" translate="no">chevron_left</span>
          </button>
          <button class="car-arrow car-arrow-right" @click="nextSlide" :aria-label="t('business.next')">
            <span class="material-icons notranslate" translate="no">chevron_right</span>
          </button>

          <!-- Dots -->
          <div class="car-dots" role="tablist" :aria-label="t('business.gallery')">
            <button
              v-for="(_, dotIdx) in galleryImages"
              :key="dotIdx"
              class="car-dot"
              :class="{ 'car-dot-active': dotIdx === carouselIndex }"
              role="tab"
              :aria-label="`${t('business.photo')} ${dotIdx + 1} ${t('business.of')} ${galleryImages.length}`"
              :aria-selected="dotIdx === carouselIndex"
              @click="setSlide(dotIdx)"
            ></button>
          </div>
        </template>
      </div>
    </section>

    <!-- ══════════════════════════════════════════ -->
    <!-- SECTION 4.5 · ACTIVITY CONTACT CARD        -->
    <!-- ══════════════════════════════════════════ -->
    <section v-if="isActivity && (business.whatsapp || business.phone)" class="biz-section">
      <div class="section-card contact-card">
        <div class="contact-header">
          <h3 class="contact-title">{{ t('business.activityBookingTitle') }}</h3>
          <p class="contact-sub">{{ t('business.activityBookingSub') }}</p>
        </div>

        <div class="contact-actions">
          <a
            v-if="business.whatsapp"
            :href="activityWaHref"
            target="_blank"
            rel="noopener noreferrer"
            class="contact-btn contact-btn--wa"
            :aria-label="`${t('business.bookWhatsapp')} - ${bizName}`"
            @click="logActivityContact('whatsapp')"
          >
            <span class="material-icons notranslate" translate="no">chat</span>
            {{ t('business.bookWhatsapp') }}
          </a>

          <a
            v-if="business.phone"
            :href="`tel:${business.phone}`"
            class="contact-btn contact-btn--call"
            :aria-label="`${t('business.call')}: ${business.phone}`"
            @click="logActivityContact('call')"
          >
            <span class="material-icons notranslate" translate="no">phone_in_talk</span>
            {{ t('business.call') }}
          </a>
        </div>
      </div>
    </section>

    <!-- ══════════════════════════════════════════ -->
    <!-- SECTION 5 · SOCIALS & CONTACT             -->
    <!-- ══════════════════════════════════════════ -->
    <section v-if="hasSocials" class="biz-section">
      <div class="section-header">
        <span class="section-accent"></span>
        <h2 class="section-title">{{ business.supplier_name || t('business.contactUs') }}</h2>
      </div>
      
      <!-- QUIÉNES SOMOS DEL PROVEEDOR -->
      <p v-if="bizSupplierDescription" class="about-text about-text--supplier">
        {{ bizSupplierDescription }}
      </p>

      <div class="socials-grid">

        <!-- WhatsApp -->
        <button
          v-if="business.whatsapp && !isActivity"
          class="social-btn social-wa"
          @click="openWhatsApp"
        >
          <svg class="social-svg" viewBox="0 0 24 24" fill="currentColor">
            <path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/>
          </svg>
          <span class="social-label">WhatsApp</span>
        </button>

        <!-- Instagram -->
        <button
          v-if="business.instagram"
          class="social-btn social-ig"
          @click="openInstagram"
        >
          <svg class="social-svg" viewBox="0 0 24 24" fill="currentColor">
            <path d="M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zm0-2.163c-3.259 0-3.667.014-4.947.072-4.358.2-6.78 2.618-6.98 6.98-.059 1.281-.073 1.689-.073 4.948 0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98 1.281.058 1.689.072 4.948.072 3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98-1.281-.059-1.69-.073-4.949-.073zm0 5.838c-3.403 0-6.162 2.759-6.162 6.162s2.759 6.163 6.162 6.163 6.162-2.759 6.162-6.163c0-3.403-2.759-6.162-6.162-6.162zm0 10.162c-2.209 0-4-1.79-4-4 0-2.209 1.791-4 4-4s4 1.791 4 4c0 2.21-1.791 4-4 4zm6.406-11.845c-.796 0-1.441.645-1.441 1.44s.645 1.44 1.441 1.44c.795 0 1.439-.645 1.439-1.44s-.644-1.44-1.439-1.44z"/>
          </svg>
          <span class="social-label">Instagram</span>
        </button>

        <!-- Facebook -->
        <button
          v-if="business.facebook"
          class="social-btn social-fb"
          @click="openFacebook"
        >
          <svg class="social-svg" viewBox="0 0 24 24" fill="currentColor">
            <path d="M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z"/>
          </svg>
          <span class="social-label">Facebook</span>
        </button>

        <!-- Google Maps -->
        <button
          v-if="business.latitude || business.address"
          class="social-btn social-maps"
          @click="openMaps"
        >
          <span class="material-icons social-maps-icon notranslate" translate="no">place</span>
          <span class="social-label">Google Maps</span>
        </button>

        <!-- Phone -->
        <button
          v-if="business.phone && !isActivity"
          class="social-btn social-phone"
          @click="callPhone"
        >
          <span class="material-icons social-phone-icon notranslate" translate="no">call</span>
          <span class="social-label">{{ t('business.call') }}</span>
        </button>

      </div>
    </section>

    <!-- ══════════════════════════════════════════ -->
    <!-- SECTION · ACTIVIDADES DEL NEGOCIO         -->
    <!-- ══════════════════════════════════════════ -->
    <section v-if="relatedActivities.length > 0" class="biz-section">
      <div class="section-header">
        <span class="section-accent"></span>
        <h2 class="section-title">{{ t('business.ourActivities') }}</h2>
      </div>
      <div class="activities-list">
        <button
          v-for="act in relatedActivities"
          :key="act.id"
          class="activity-row"
          @click="router.push(`/business/${act.id}`)"
        >
          <AppImage
            :src="act.image_url"
            type="business"
            :alt="(locale === 'en' && act.name_en) ? act.name_en : act.name"
            imgClass="activity-row__img"
          />
          <div class="activity-row__info">
            <p class="activity-row__name">{{ (locale === 'en' && act.name_en) ? act.name_en : act.name }}</p>
            <p v-if="act.category" class="activity-row__cat">{{ act.category }}</p>
          </div>
          <span class="material-icons activity-row__arrow notranslate" translate="no">chevron_right</span>
        </button>
      </div>
    </section>

    <!-- ══════════════════════════════════════════ -->
    <!-- SECTION 6 · COUPONS / OFFERS              -->
    <!-- ══════════════════════════════════════════ -->
    <section v-if="coupons.length > 0" class="biz-section">
      <div class="section-header">
        <span class="section-accent"></span>
        <h2 class="section-title">{{ t('business.offers') }}</h2>
      </div>
      <div class="coupons-grid">
        <div v-for="coupon in coupons" :key="coupon.id" class="coupon-card">
          <div class="coupon-top">
            <span class="coupon-pct">{{ coupon.discount_percentage }}<sup>%</sup></span>
            <FavoriteButton
              item-type="coupon"
              :item-id="coupon.id"
              :item-name="coupon.title"
              :item-image="coupon.image_url || undefined"
            />
          </div>
          <div class="coupon-divider"></div>
          <h3 class="coupon-title">{{ coupon.title }}</h3>
          <p class="coupon-desc">{{ coupon.description }}</p>
          <span class="coupon-off">{{ t('coupons.off') }}</span>
        </div>
      </div>
    </section>

  </div>
</template>

<style scoped>
/* ═══════════════════════════════════════════════
   BASE
═══════════════════════════════════════════════ */
.biz-page {
  min-height: 100dvh;
  background: var(--bg-primary);
  color: var(--text-primary);
  font-family: 'Space Grotesk', system-ui, sans-serif;
}

/* ═══════════════════════════════════════════════
   HERO
═══════════════════════════════════════════════ */
.hero {
  position: relative;
  height: 300px;
  overflow: hidden;
  flex-shrink: 0;
}

.hero-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transform: scale(1.03);
  transition: transform 10s ease;
}

@media (hover: hover) and (pointer: fine) {
  .hero:hover .hero-img { transform: scale(1); }
}

.hero-gradient {
  position: absolute;
  inset: 0;
  background: linear-gradient(
    to bottom,
    rgba(0, 0, 0, 0.25) 0%,
    rgba(0, 0, 0, 0.1) 30%,
    rgba(0, 0, 0, 0.6) 70%,
    rgba(0, 0, 0, 0.88) 100%
  );
}

.hero-btn {
  position: absolute;
  top: 20px;
  z-index: 10;
  width: 44px;
  height: 44px;
  border-radius: 50%;
  background: rgba(0, 0, 0, 0.45);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  touch-action: manipulation;
  transition: background 0.2s, transform 0.2s;
}

.hero-btn:hover { background: rgba(0,0,0,0.65); }
.hero-btn:focus-visible { outline: 2px solid var(--cat-color, #fee715); outline-offset: 2px; }
.hero-back { left: 18px; }
.hero-back:hover { transform: translateX(-2px); }

.hero-fav {
  position: absolute;
  top: 20px;
  right: 18px;
  z-index: 10;
}

/* Centered name block */
.hero-body {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  padding: 0 24px 28px;
  color: #fff;
}

.hero-cat {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  background: var(--cat-color, #fee715);
  color: var(--cat-text, #101820);
  font-size: 0.8rem;
  font-weight: 800;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  padding: 5px 14px;
  border-radius: 100px;
  margin-bottom: 10px;
  box-shadow: 0 4px 16px rgba(var(--cat-rgb, 254,231,21), 0.35);
}

.hero-tagline {
  margin: 8px 0 0;
  font-size: 0.875rem;
  font-weight: 500;
  color: rgba(255,255,255,0.65);
  letter-spacing: 0.02em;
  font-style: italic;
}

.hero-cat-icon {
  font-size: 1rem;
}

.hero-name {
  font-size: clamp(1.6rem, 6vw, 2.4rem);
  font-weight: 900;
  margin: 0;
  letter-spacing: -0.02em;
  line-height: 1.1;
  text-shadow: 0 2px 12px rgba(0,0,0,0.5);
}

.hero-rule {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, transparent, var(--cat-color, #fee715) 40%, transparent);
  opacity: 0.9;
}

/* ═══════════════════════════════════════════════
   PILLS ROW
═══════════════════════════════════════════════ */
.pills-scroll-wrap {
  overflow-x: auto;
  scrollbar-width: none;
  padding: 18px 18px 4px;
}
.pills-scroll-wrap::-webkit-scrollbar { display: none; }

.pills-row {
  display: flex;
  gap: 10px;
  width: max-content;
}

.pills-scroll-wrap--flush { padding: 0; }
.pills-row--wrap { flex-wrap: wrap; white-space: normal; width: auto; }

.pill {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 100px;
  padding: 8px 14px;
  font-size: 0.82rem;
  font-weight: 700;
  color: var(--text-secondary);
  white-space: nowrap;
  text-decoration: none;
  transition: border-color 0.2s, color 0.2s;
}

.pill:hover { border-color: var(--cat-color, #fee715); color: var(--text-primary); }

.pill-icon {
  font-size: 1rem;
  color: var(--cat-color, #fee715);
}

.pill-text { color: var(--text-primary); }

/* ═══════════════════════════════════════════════
   SECTION COMMON
═══════════════════════════════════════════════ */
.biz-section {
  padding: 24px 18px;
  border-bottom: 1px solid var(--border-color);
}
.biz-section:last-of-type { border-bottom: none; }

.section-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 18px;
}

.section-header--tight { margin-bottom: 12px; }

.section-accent {
  display: block;
  width: 4px;
  height: 22px;
  background: var(--cat-color, #fee715);
  border-radius: 4px;
  flex-shrink: 0;
  box-shadow: 0 0 8px rgba(var(--cat-rgb, 254,231,21), 0.5);
}

.section-title {
  font-size: 1.05rem;
  font-weight: 900;
  margin: 0;
  letter-spacing: -0.01em;
}

/* ═══════════════════════════════════════════════
   CAROUSEL
═══════════════════════════════════════════════ */
.carousel-wrap {
  position: relative;
  border-radius: 18px;
  overflow: hidden;
  aspect-ratio: 16/9;
  background: var(--bg-secondary);
}

.carousel-track {
  width: 100%;
  height: 100%;
  position: relative;
}

.carousel-slide {
  position: absolute;
  inset: 0;
  opacity: 0;
  transition: opacity 0.45s ease;
  pointer-events: none;
}

.carousel-slide.slide-active {
  opacity: 1;
  pointer-events: auto;
}

.carousel-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.car-arrow {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  width: 44px;
  height: 44px;
  border-radius: 50%;
  background: rgba(0, 0, 0, 0.55);
  backdrop-filter: blur(8px);
  border: 1px solid rgba(255,255,255,0.18);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  touch-action: manipulation;
  z-index: 5;
  transition: background 0.2s, transform 0.2s;
}

.car-arrow:hover { background: rgba(0,0,0,0.75); }
.car-arrow:focus-visible { outline: 2px solid var(--cat-color, #fee715); outline-offset: 2px; }
.car-arrow-left  { left: 8px; }
.car-arrow-right { right: 8px; }

.car-dots {
  position: absolute;
  bottom: 10px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  gap: 6px;
  z-index: 5;
}

.car-dot {
  position: relative;
  width: 7px;
  height: 7px;
  border-radius: 50%;
  border: none;
  padding: 0;
  background: rgba(255,255,255,0.45);
  cursor: pointer;
  touch-action: manipulation;
  transition: background 0.2s, transform 0.2s;
}

/* Expandir área de toque sin cambiar el visual */
.car-dot::before {
  content: '';
  position: absolute;
  inset: -10px;
}

.car-dot:focus-visible { outline: 2px solid var(--cat-color, #fee715); outline-offset: 4px; border-radius: 50%; }

.car-dot-active {
  background: var(--cat-color, #fee715);
  transform: scale(1.3);
}

/* ═══════════════════════════════════════════════
   ABOUT
═══════════════════════════════════════════════ */
.about-text {
  font-size: 0.95rem;
  line-height: 1.7;
  color: var(--text-secondary);
  margin: 0;
}

.about-text--main {
  font-size: 1rem;
  margin-bottom: 24px;
}

.about-text--supplier {
  margin-bottom: 24px;
}

/* ═══════════════════════════════════════════════
   SOCIALS GRID
═══════════════════════════════════════════════ */
.socials-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}

.social-btn {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 18px 12px;
  border-radius: 18px;
  border: 1.5px solid var(--border-color);
  background: var(--bg-secondary);
  cursor: pointer;
  font-family: inherit;
  transition: transform 0.25s cubic-bezier(0.34,1.56,0.64,1), border-color 0.2s, box-shadow 0.2s;
}

.social-btn:hover { transform: scale(1.04); }
.social-btn:active { transform: scale(0.97); }
.social-btn:focus-visible { outline: 2px solid var(--cat-color, #fee715); outline-offset: 2px; }

.social-svg {
  width: 32px;
  height: 32px;
}

.social-maps-icon {
  font-size: 2rem;
}

.social-label {
  font-size: 0.78rem;
  font-weight: 800;
  letter-spacing: 0.02em;
}

/* Brand colors */
.social-wa {
  border-color: rgba(37, 211, 102, 0.3);
  color: #25D366;
}
.social-wa:hover { box-shadow: 0 4px 20px rgba(37, 211, 102, 0.25); border-color: #25D366; }

.social-ig {
  border-color: rgba(228, 64, 95, 0.3);
  color: #E4405F;
}
.social-ig:hover { box-shadow: 0 4px 20px rgba(228, 64, 95, 0.25); border-color: #E4405F; }

.social-fb {
  border-color: rgba(24, 119, 242, 0.3);
  color: #1877F2;
}
.social-fb:hover { box-shadow: 0 4px 20px rgba(24, 119, 242, 0.25); border-color: #1877F2; }

.social-maps {
  border-color: rgba(234, 67, 53, 0.3);
  color: #EA4335;
}
.social-maps:hover { box-shadow: 0 4px 20px rgba(234, 67, 53, 0.25); border-color: #EA4335; }

.social-phone {
  border-color: rgba(16, 185, 129, 0.3);
  color: #10B981;
}
.social-phone:hover { box-shadow: 0 4px 20px rgba(16, 185, 129, 0.25); border-color: #10B981; }

.social-phone-icon {
  font-size: 2rem;
}

/* ═══════════════════════════════════════════════
   ACTIVITY CONTACT CARD
═══════════════════════════════════════════════ */
.section-card {
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 1.25rem;
  padding: 1.25rem;
}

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
.contact-btn:focus-visible { outline: 2px solid var(--cat-color, #fee715); outline-offset: 2px; }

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

/* ═══════════════════════════════════════════════
   COUPONS
═══════════════════════════════════════════════ */
.coupons-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 14px;
}

.coupon-card {
  position: relative;
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 18px;
  padding: 22px;
  overflow: hidden;
  transition: transform 0.25s, box-shadow 0.25s;
}

.coupon-card::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0;
  height: 3px;
  background: var(--cat-color, #fee715);
  box-shadow: 0 2px 10px rgba(var(--cat-rgb, 254,231,21), 0.4);
}

.coupon-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0,0,0,0.25);
}

.coupon-card:active { transform: scale(0.98); }

.coupon-top {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 16px;
}

.coupon-pct {
  font-size: 2.8rem;
  font-weight: 900;
  line-height: 1;
  color: var(--cat-color, #fee715);
}

.coupon-pct sup { font-size: 1.2rem; font-weight: 700; }

.coupon-divider { height: 1px; background: var(--border-color); margin-bottom: 14px; }

.coupon-title {
  font-size: 1rem;
  font-weight: 800;
  margin: 0 0 6px;
}

.coupon-desc {
  font-size: 0.85rem;
  line-height: 1.5;
  color: var(--text-secondary);
  margin: 0;
}

.coupon-off {
  position: absolute;
  bottom: 14px;
  right: 16px;
  font-size: 0.7rem;
  font-weight: 900;
  letter-spacing: 0.2em;
  color: var(--cat-color, #fee715);
  opacity: 0.5;
}

/* ═══════════════════════════════════════════════
   STATES
═══════════════════════════════════════════════ */
.state-full {
  min-height: 100dvh;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 16px;
  padding: 40px;
  text-align: center;
}

.spinner {
  width: 42px;
  height: 42px;
  border: 3px solid var(--border-color);
  border-top-color: #fee715;
  border-radius: 50%;
  animation: spin 0.75s infinite linear;
}

@keyframes spin { to { transform: rotate(360deg); } }

.state-icon { font-size: 3rem; color: var(--text-secondary); opacity: 0.35; }
.state-msg  { font-size: 0.95rem; color: var(--text-secondary); margin: 0; }
.state-title { font-size: 1.4rem; font-weight: 900; margin: 0; }
.state-sub  { font-size: 0.9rem; color: var(--text-secondary); max-width: 300px; margin: 0; }

.btn-retry {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 12px 24px;
  background: #fee715;
  color: #101820;
  border: none;
  border-radius: 12px;
  font-family: inherit;
  font-size: 0.9rem;
  font-weight: 800;
  cursor: pointer;
  transition: filter 0.2s;
  margin-top: 8px;
}

.btn-retry:hover { filter: brightness(1.08); }

/* ═══════════════════════════════════════════════
   RESPONSIVE
═══════════════════════════════════════════════ */
@media (min-width: 600px) {
  .hero { height: 380px; }
  .hero-name { font-size: 2.6rem; }
  .socials-grid { grid-template-columns: repeat(4, 1fr); }
  .biz-section { padding: 28px 24px; }
}

@media (prefers-reduced-motion: reduce) {
  .hero-img { transition: none; transform: none !important; }
  .carousel-slide { transition: none; }
  .social-btn, .social-btn:hover, .social-btn:active { transform: none; }
  .coupon-card, .coupon-card:hover, .coupon-card:active { transform: none; }
  .car-dot, .car-dot-active { transition: none; transform: none; }
  .car-arrow { transition: none; }
  .hero-btn { transition: none; }
}

/* ═══════════════════════════════════════════════
   PARENT BUSINESS CARD (activity → business)
═══════════════════════════════════════════════ */
.parent-biz-card {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  width: 100%;
  background: var(--bg-card, rgba(255,255,255,0.05));
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: 14px;
  padding: 0.75rem;
  cursor: pointer;
  text-align: left;
  transition: background 0.15s;
}
.parent-biz-card:active { background: rgba(255,255,255,0.08); }
.parent-biz-card__img {
  width: 56px;
  height: 56px;
  object-fit: cover;
  border-radius: 10px;
  flex-shrink: 0;
}
.parent-biz-card__info { flex: 1; min-width: 0; }
.parent-biz-card__name {
  font-size: 0.95rem;
  font-weight: 700;
  color: var(--text-primary);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  margin: 0 0 2px;
}
.parent-biz-card__cat {
  font-size: 0.75rem;
  color: var(--color-primary, #f5c518);
  margin: 0 0 2px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.parent-biz-card__area {
  font-size: 0.75rem;
  color: var(--text-secondary);
  margin: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.parent-biz-card__arrow {
  color: var(--text-secondary);
  flex-shrink: 0;
}

/* ═══════════════════════════════════════════════
   RELATED ACTIVITIES LIST (business → activities)
═══════════════════════════════════════════════ */
.activities-list { display: flex; flex-direction: column; gap: 0.5rem; }
.activity-row {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  width: 100%;
  background: var(--bg-card, rgba(255,255,255,0.05));
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: 14px;
  padding: 0.75rem;
  cursor: pointer;
  text-align: left;
  transition: background 0.15s;
}
.activity-row:active { background: rgba(255,255,255,0.08); }
.activity-row__img {
  width: 52px;
  height: 52px;
  object-fit: cover;
  border-radius: 10px;
  flex-shrink: 0;
}
.activity-row__info { flex: 1; min-width: 0; display: flex; flex-direction: column; justify-content: center; }
.activity-row__name {
  font-size: 0.9rem;
  font-weight: 700;
  color: var(--text-primary);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  margin: 0;
  line-height: 1.2;
}
.activity-row__cat {
  font-size: 0.75rem;
  color: var(--text-secondary);
  margin: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.activity-row__arrow {
  color: var(--text-secondary);
  flex-shrink: 0;
}
</style>
