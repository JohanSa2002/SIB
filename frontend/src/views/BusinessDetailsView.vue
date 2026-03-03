<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { businessService } from '@/services/businessService'
import { couponsService } from '@/services/couponsService'
import type { Business, Coupon } from '@/types'
import FavoriteButton from '@/components/FavoriteButton.vue'
import { getImageUrl as utilGetImageUrl } from '@/utils/imageUrl'

const route = useRoute()
const router = useRouter()
const { t } = useI18n()
const business = ref<Business | null>(null)
const coupons = ref<Coupon[]>([])
const isLoading = ref(true)

import { analyticsService } from '@/services/analyticsService'

onMounted(async () => {
  const id = route.params.id as string
  try {
    const [bizData, allCoupons] = await Promise.all([
      businessService.getBusiness(id),
      couponsService.getAllCoupons({ active_only: true })
    ])
    business.value = bizData
    // Filter coupons for this business
    coupons.value = allCoupons.filter(c => c.business_id === id)
    
    analyticsService.logEvent({
        event_name: 'screen_view',
        screen_name: 'BusinessDetails',
        item_id: bizData.name,
        properties: { business_id: id }
    })
  } catch (e) {
    console.error('Failed to load business details', e)
  } finally {
    isLoading.value = false
  }
})

function getImageUrl(path: string | null | undefined) {
  return utilGetImageUrl(path, 'business')
}

const goBack = () => router.back()

function openDirections() {
  if (business.value?.latitude && business.value?.longitude) {
    window.open(`https://www.google.com/maps/dir/?api=1&destination=${business.value.latitude},${business.value.longitude}`, '_blank')
  } else if (business.value?.address) {
    window.open(`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(business.value.address + ' ' + (business.value.area || ''))}`, '_blank')
  }
}

</script>

<template>
  <div class="business-details-view" v-if="!isLoading && business">
    <!-- Hero Section -->
    <div class="hero-section">
      <img :src="getImageUrl(business.image_url)" alt="Business Image" class="hero-image" />
      <div class="hero-overlay"></div>
      
      <button class="back-floating" @click="goBack">
        <span class="material-icons">arrow_back</span>
      </button>

      <div class="fav-floating">
        <FavoriteButton 
          item-type="business" 
          :item-id="business.id" 
          :item-name="business.name"
          :item-image="business.image_url || undefined"
        />
      </div>

      <div class="hero-content">
        <div class="category-badge premium-font">{{ business.category }}</div>
        <h1 class="business-name premium-font">{{ business.name }}</h1>
        <div class="area-tag">
          <span class="material-icons">location_on</span>
          {{ business.area }}
        </div>
      </div>
    </div>

    <!-- Details Content -->
    <div class="details-container">
      <div class="premium-story">
        <h2 class="premium-font">{{ business.description ? t('business.aboutUs') : t('business.detailsTitle') }}</h2>
        <p>"{{ business.description || t('business.detailsDescription') }}"</p>
      </div>

      <!-- Highlights Grid (Inspired by the frame) -->
      <div class="highlights-grid">
        <div class="highlight-item">
          <div class="highlight-header">
            <h3 class="premium-font">{{ t('business.timelessHeritage') }}</h3>
            <div class="divider"></div>
          </div>
          <p>{{ t('business.timelessHeritageDesc') }}</p>
        </div>
        
        <div class="highlight-item">
          <div class="highlight-header">
            <h3 class="premium-font">{{ t('business.worldClassDishes') }}</h3>
            <div class="divider"></div>
          </div>
          <p>{{ t('business.worldClassDishesDesc') }}</p>
        </div>

        <div class="highlight-item">
          <div class="highlight-header">
            <h3 class="premium-font">{{ t('business.emotionElegance') }}</h3>
            <div class="divider"></div>
          </div>
          <p>{{ t('business.emotionEleganceDesc') }}</p>
        </div>

        <div class="highlight-item">
          <div class="highlight-header">
            <h3 class="premium-font">{{ t('business.unmatchedExperience') }}</h3>
            <div class="divider"></div>
          </div>
          <p>{{ t('business.unmatchedExperienceDesc') }}</p>
        </div>
      </div>

      <!-- Info Section -->
      <div class="info-sections">
        <div class="info-card">
          <span class="material-icons">map</span>
          <div class="info-text">
            <h4>{{ t('business.address') }}</h4>
            <p>{{ business.address }}</p>
            <button v-if="business.latitude || business.address" class="track-directions-btn" @click="openDirections">
              <span class="material-icons">directions</span>
              {{ t('business.getDirections') || 'Cómo llegar' }}
            </button>
          </div>
        </div>
        
        <div class="info-card">
          <span class="material-icons">phone</span>
          <div class="info-text">
            <h4>{{ t('business.contact') }}</h4>
            <p>{{ business.phone || t('common.notAvailable') }}</p>
          </div>
        </div>

        <div v-if="business.website" class="info-card">
          <span class="material-icons">public</span>
          <div class="info-text">
            <h4>Página Web</h4>
            <a :href="business.website" target="_blank" class="website-link">{{ business.website }}</a>
          </div>
        </div>

        <div v-if="business.social_media" class="info-card">
          <span class="material-icons">language</span>
          <div class="info-text">
            <h4>{{ t('business.socialMedia') }}</h4>
            <p>{{ business.social_media }}</p>
          </div>
        </div>
      </div>

      <!-- Offers Section -->
      <div v-if="coupons.length > 0" class="offers-section">
        <h2 class="section-title premium-font">{{ t('business.availableOffers') }}</h2>
        <div class="coupons-grid">
          <div v-for="coupon in coupons" :key="coupon.id" class="coupon-card-detail">
            <div class="coupon-header-flex">
              <div class="coupon-discount">{{ coupon.discount_percentage }}% OFF</div>
              <FavoriteButton 
                item-type="coupon" 
                :item-id="coupon.id" 
                :item-name="coupon.title"
                :item-image="coupon.image_url || undefined"
              />
            </div>
            <div class="coupon-info">
              <h3>{{ coupon.title }}</h3>
              <p>{{ coupon.description }}</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>

  <div v-else-if="isLoading" class="loading-full">
    <div class="loader"></div>
    <p>{{ t('business.loadingPremium') }}</p>
  </div>
</template>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,400;0,700;0,900;1,400&display=swap');

.business-details-view {
  min-height: 100vh;
  background: var(--bg-primary);
  color: var(--text-primary);
  padding-bottom: 60px;
}

.premium-font {
  font-family: 'Playfair Display', serif;
}

/* Hero Section */
.hero-section {
  position: relative;
  height: 60vh;
  width: 100%;
  overflow: hidden;
}

.hero-image {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.hero-overlay {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(to bottom, rgba(0,0,0,0.2) 0%, rgba(0,0,0,0.8) 100%);
}

.back-floating {
  position: absolute;
  top: 20px;
  left: 20px;
  background: rgba(255,255,255,0.2);
  backdrop-filter: blur(10px);
  border: none;
  width: 44px;
  height: 44px;
  border-radius: 50%;
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  z-index: 10;
}

.fav-floating {
  position: absolute;
  top: 20px;
  right: 20px;
  z-index: 10;
}

.coupon-header-flex {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
}

.hero-content {
  position: absolute;
  bottom: 40px;
  left: 40px;
  right: 40px;
  color: white;
}

.category-badge {
  background: var(--active-color);
  color: white;
  padding: 6px 16px;
  border-radius: 100px;
  display: inline-block;
  font-size: 0.9rem;
  font-weight: 700;
  margin-bottom: 16px;
  text-transform: uppercase;
  letter-spacing: 1px;
}

.business-name {
  font-size: 3.5rem;
  margin: 0 0 12px 0;
  line-height: 1.1;
}

.area-tag {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 1.2rem;
  opacity: 0.9;
}

/* Content */
.details-container {
  max-width: 1000px;
  margin: -60px auto 0;
  position: relative;
  background: var(--bg-primary);
  border-top: 1px solid var(--border-color);
  border-radius: 40px 40px 0 0;
  padding: 60px 40px;
  box-shadow: 0 -20px 60px rgba(0,0,0,0.5);
}

.premium-story {
  text-align: center;
  max-width: 700px;
  margin: 0 auto 60px;
}

.premium-story h2 {
  font-size: 2.2rem;
  margin-bottom: 24px;
  color: var(--text-primary);
}

.premium-story p {
  font-size: 1.2rem;
  font-style: italic;
  color: var(--text-secondary);
  line-height: 1.6;
}

/* Highlights Grid */
.highlights-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 40px;
  margin-bottom: 80px;
}

.highlight-item {
  padding: 20px;
}

.highlight-header {
  margin-bottom: 16px;
}

.highlight-header h3 {
  font-size: 1.4rem;
  margin-bottom: 8px;
}

.divider {
  width: 40px;
  height: 3px;
  background: var(--active-color);
  border-radius: 2px;
}

.highlight-item p {
  color: var(--text-secondary);
  line-height: 1.5;
}

/* Info Cards */
.info-sections {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 20px;
  margin-bottom: 80px;
}

.info-card {
  background: var(--bg-secondary);
  padding: 24px;
  border-radius: 20px;
  display: flex;
  align-items: flex-start;
  gap: 16px;
}

.info-card .material-icons {
  color: var(--active-color);
  font-size: 1.8rem;
  background: var(--active-bg);
  padding: 10px;
  border-radius: 12px;
}

.info-text h4 {
  margin: 0 0 4px 0;
  font-size: 0.9rem;
  text-transform: uppercase;
  color: var(--text-secondary);
  letter-spacing: 1px;
}

.info-text p {
  margin: 0;
  font-size: 1.1rem;
  font-weight: 600;
}

.track-directions-btn {
  background: var(--active-color);
  color: #101820;
  border: none;
  padding: 10px 18px;
  border-radius: 12px;
  font-weight: 700;
  cursor: pointer;
  margin-top: 12px;
  display: flex;
  align-items: center;
  gap: 8px;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

.track-directions-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(254, 231, 21, 0.3);
  filter: brightness(1.1);
}

.website-link {
  color: var(--active-color);
  text-decoration: none;
  font-weight: 600;
  font-size: 1.1rem;
  transition: opacity 0.2s;
}

.website-link:hover {
  opacity: 0.8;
  text-decoration: underline;
}

/* Offers Section */
.offers-section {
  border-top: 1px solid var(--border-color);
  padding-top: 60px;
}

.section-title {
  font-size: 2rem;
  margin-bottom: 40px;
}

.coupons-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 24px;
}

.coupon-card-detail {
  background: var(--card-bg);
  border: 2px dashed var(--active-color);
  padding: 24px;
  border-radius: 16px;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.coupon-discount {
  font-size: 1.5rem;
  font-weight: 900;
  color: var(--active-color);
}

.coupon-info h3 {
  margin: 0 0 8px 0;
  font-size: 1.2rem;
}

.coupon-info p {
  margin: 0;
  color: var(--text-secondary);
  font-size: 0.95rem;
}

/* Loader */
.loading-full {
  height: 100vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 20px;
}

.loader {
  width: 50px;
  height: 50px;
  border: 3px solid var(--bg-secondary);
  border-top-color: var(--active-color);
  border-radius: 50%;
  animation: spin 1s infinite linear;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

@media (max-width: 768px) {
  .hero-section { height: 50vh; }
  .business-name { font-size: 2.5rem; }
  .highlights-grid { grid-template-columns: 1fr; }
  .details-container { padding: 40px 20px; }
  .hero-content { left: 20px; bottom: 30px; }
}
</style>

