<template>
  <div class="shuttle-skeleton glass-effect" aria-hidden="true">
    <!-- image area -->
    <div class="sk-image"></div>
    <!-- body -->
    <div class="sk-body">
      <div class="sk-route">
        <div class="sk-line sk-loc"></div>
        <div class="sk-arrow"></div>
        <div class="sk-line sk-loc"></div>
      </div>
      <div class="sk-tags">
        <div class="sk-tag"></div>
        <div class="sk-tag sk-tag--sm"></div>
      </div>
      <div class="sk-footer">
        <div class="sk-price"></div>
        <div class="sk-btn-circle"></div>
      </div>
    </div>
  </div>
</template>

<style scoped>
@keyframes shimmer {
  0% { background-position: -400px 0; }
  100% { background-position: 400px 0; }
}

.shimmer {
  background: linear-gradient(
    90deg,
    var(--bg-secondary) 25%,
    var(--border-color) 50%,
    var(--bg-secondary) 75%
  );
  background-size: 800px 100%;
  animation: shimmer 1.4s infinite linear;
  border-radius: 0.5rem;
}

.shuttle-skeleton {
  border-radius: 1.5rem;
  overflow: hidden;
  border: 1px solid var(--border-color);
  background: var(--card-bg);
  display: flex;
  flex-direction: column;
}

.sk-image {
  height: 180px;
  width: 100%;
  background: linear-gradient(
    90deg,
    var(--bg-secondary) 25%,
    var(--border-color) 50%,
    var(--bg-secondary) 75%
  );
  background-size: 800px 100%;
  animation: shimmer 1.4s infinite linear;
}

.sk-body {
  padding: 1.25rem;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.sk-route {
  display: flex;
  align-items: center;
  gap: 0.75rem;
}

.sk-line {
  background: linear-gradient(
    90deg,
    var(--bg-secondary) 25%,
    var(--border-color) 50%,
    var(--bg-secondary) 75%
  );
  background-size: 800px 100%;
  animation: shimmer 1.4s infinite linear;
  border-radius: 0.375rem;
  height: 14px;
}

.sk-loc {
  width: 80px;
}

.sk-arrow {
  width: 20px;
  height: 12px;
  border-radius: 3px;
  background: var(--border-color);
  flex-shrink: 0;
}

.sk-tags {
  display: flex;
  gap: 0.75rem;
}

.sk-tag {
  height: 24px;
  width: 80px;
  border-radius: 0.5rem;
  background: linear-gradient(
    90deg,
    var(--bg-secondary) 25%,
    var(--border-color) 50%,
    var(--bg-secondary) 75%
  );
  background-size: 800px 100%;
  animation: shimmer 1.4s infinite linear;
}

.sk-tag--sm {
  width: 60px;
}

.sk-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-top: 1rem;
  border-top: 1px solid var(--border-color);
}

.sk-price {
  height: 28px;
  width: 64px;
  border-radius: 0.375rem;
  background: linear-gradient(
    90deg,
    var(--bg-secondary) 25%,
    var(--border-color) 50%,
    var(--bg-secondary) 75%
  );
  background-size: 800px 100%;
  animation: shimmer 1.4s infinite linear;
}

.sk-btn-circle {
  width: 44px;
  height: 44px;
  border-radius: 50%;
  background: linear-gradient(
    90deg,
    var(--bg-secondary) 25%,
    var(--border-color) 50%,
    var(--bg-secondary) 75%
  );
  background-size: 800px 100%;
  animation: shimmer 1.4s infinite linear;
}

@media (prefers-reduced-motion: reduce) {
  .sk-image, .sk-line, .sk-tag, .sk-price, .sk-btn-circle {
    animation: none;
    background: var(--bg-secondary);
  }
}
</style>
