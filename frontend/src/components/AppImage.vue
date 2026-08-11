<template>
  <div
    class="app-image-wrapper"
    :class="{ 'is-loading': !isLoaded, [wrapperClass]: !!wrapperClass }"
    :style="aspectRatio ? { aspectRatio } : undefined"
  >
    <img
      :src="resolvedSrc"
      :alt="alt"
      :loading="priority ? 'eager' : 'lazy'"
      :fetchpriority="priority ? 'high' : 'auto'"
      decoding="async"
      @load="handleLoad"
      @error="handleError"
      class="app-image-content"
      :class="{ 'is-loaded': isLoaded, [imgClass]: !!imgClass }"
    />
  </div>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'
import { getImageUrl } from '@/utils/imageUrl'

const props = withDefaults(defineProps<{
  src?: string | null;
  alt?: string;
  type?: 'taxi' | 'shuttle' | 'business' | 'coupon';
  priority?: boolean;
  errorFallback?: string;
  wrapperClass?: string;
  imgClass?: string;
  /** Optional CLS guardrail, e.g. "16/9" or "1/1". Reserves space for the
   * wrapper before the image loads. Opt-in only — existing usages that
   * already size their wrapper via CSS are unaffected. */
  aspectRatio?: string;
}>(), {
  priority: false,
  wrapperClass: '',
  imgClass: ''
});

const isLoaded = ref(false)
const isError = ref(false)

const resolvedSrc = computed(() => {
  if (isError.value && props.errorFallback) return props.errorFallback
  return getImageUrl(props.src, props.type)
})

function handleLoad() {
  isLoaded.value = true
}

function handleError(_e: Event) {
  isError.value = true
  isLoaded.value = true
}
</script>

<style scoped>
.app-image-wrapper {
  position: relative;
  overflow: hidden;
  display: flex;
  justify-content: center;
  align-items: center;
  background-color: transparent;
  width: 100%;
  height: 100%;
}
.app-image-wrapper.is-loading {
  background: linear-gradient(90deg, #f3f4f6 25%, #e5e7eb 50%, #f3f4f6 75%);
  background-size: 200% 100%;
  animation: pulse 1.5s infinite;
}
.app-image-content {
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0;
  transition: opacity 0.3s ease-in-out;
}
.app-image-content.is-loaded {
  opacity: 1;
}

@media (prefers-color-scheme: dark) {
  .app-image-wrapper.is-loading {
    background: linear-gradient(90deg, #1f2937 25%, #374151 50%, #1f2937 75%);
  }
}

@keyframes pulse {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
</style>
