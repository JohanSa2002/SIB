<script setup lang="ts">
import { ref, onMounted, onUnmounted, watch } from 'vue'
import AppImage from '@/components/AppImage.vue'

const props = defineProps<{
  imageUrl?: string | null
  videoUrl?: string | null
  type?: 'taxi' | 'shuttle' | 'business' | 'coupon'
  alt?: string
  imgClass?: string
  delayMs?: number
}>()

const showingVideo = ref(false)
const videoRef = ref<HTMLVideoElement | null>(null)
let timeoutId: ReturnType<typeof setTimeout> | null = null
let intersectionObserver: IntersectionObserver | null = null
const containerRef = ref<HTMLElement | null>(null)
const isVisible = ref(false)

function startCycle() {
  if (timeoutId) clearTimeout(timeoutId)
  if (!props.videoUrl || !isVisible.value) {
    showingVideo.value = false
    return
  }
  
  // Show image initially
  showingVideo.value = false
  
  // Wait delayMs (default 2000), then show video
  timeoutId = setTimeout(() => {
    if (isVisible.value) {
      showingVideo.value = true
    }
  }, props.delayMs || 2000)
}

function handleVideoEnded() {
  // Video finished, back to image, and restart cycle
  startCycle()
}

onMounted(() => {
  if (props.videoUrl && containerRef.value) {
    intersectionObserver = new IntersectionObserver((entries) => {
      const entry = entries[0]
      isVisible.value = entry.isIntersecting
      if (entry.isIntersecting) {
        startCycle()
      } else {
        if (timeoutId) clearTimeout(timeoutId)
        showingVideo.value = false
      }
    }, { threshold: 0.1 })
    
    intersectionObserver.observe(containerRef.value)
  }
})

onUnmounted(() => {
  if (timeoutId) clearTimeout(timeoutId)
  if (intersectionObserver) intersectionObserver.disconnect()
})

watch(() => props.videoUrl, () => {
  if (props.videoUrl && isVisible.value) {
    startCycle()
  } else if (!props.videoUrl) {
    showingVideo.value = false
  }
})
</script>

<template>
  <div class="delayed-media-container" ref="containerRef">
    <transition name="fade">
      <video
        v-if="showingVideo && videoUrl"
        key="video"
        ref="videoRef"
        :src="videoUrl"
        :class="['media-layer', imgClass]"
        autoplay
        muted
        playsinline
        @ended="handleVideoEnded"
      ></video>
      <div v-else key="image" class="media-layer">
        <AppImage
          :src="imageUrl"
          :type="type"
          :alt="alt"
          :imgClass="imgClass"
        />
      </div>
    </transition>
  </div>
</template>

<style scoped>
.delayed-media-container {
  position: relative;
  width: 100%;
  height: 100%;
  overflow: hidden;
}

.media-layer {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.5s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
