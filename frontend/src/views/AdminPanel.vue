<script setup lang="ts">
import { useRouter } from 'vue-router'
const router = useRouter()

const sections = [
  {
    id: 'intel',
    label: 'Inteligencia y Control',
    icon: 'monitoring',
    items: [
      { icon: 'analytics', label: 'Análisis', desc: 'Métricas en tiempo real', route: '/admin/analytics', accent: '#fee715' },
      { icon: 'report_problem', label: 'Reportes', desc: 'Incidencias de usuarios', route: '/admin/reports', accent: '#f87171' },
    ]
  },
  {
    id: 'infra',
    label: 'Infraestructura',
    icon: 'hub',
    items: [
      { icon: 'navigation', label: 'Rutas', desc: 'Gestión de trayectos', route: '/admin/routes', accent: '#60a5fa' },
      { icon: 'location_on', label: 'Paradas', desc: 'Puntos de abordaje', route: '/admin/bus-stops', accent: '#34d399' },
      { icon: 'schedule', label: 'Horarios', desc: 'Frecuencias y salidas', route: '/admin/schedules', accent: '#a78bfa' },
    ]
  },
  {
    id: 'fleet',
    label: 'Flota y Servicios',
    icon: 'directions_bus',
    items: [
      { icon: 'airport_shuttle', label: 'Shuttles', desc: 'Viajes turísticos', route: '/admin/shuttles', accent: '#fb923c' },
      { icon: 'local_taxi', label: 'Taxis', desc: 'Directorio de conductores', route: '/admin/drivers', accent: '#fee715' },
    ]
  },
  {
    id: 'commercial',
    label: 'Ecosistema Comercial',
    icon: 'store',
    items: [
      { icon: 'storefront', label: 'Negocios', desc: 'Promos y locales', route: '/promoter', accent: '#f472b6' },
      { icon: 'local_activity', label: 'Actividades', desc: 'Experiencias y tours', route: '/promoter', accent: '#fb923c' },
    ]
  },
]
</script>

<template>
  <div class="admin-panel">
    <!-- Header -->
    <header class="panel-header">
      <div class="header-badge">
        <span class="material-icons notranslate" translate="no" aria-hidden="true">admin_panel_settings</span>
        SISTEMA CENTRAL
      </div>
      <h1>Panel de Control</h1>
      <p class="header-sub">SIBU — Administración</p>
    </header>

    <!-- Sections -->
    <div class="sections">
      <section
        v-for="section in sections"
        :key="section.id"
        class="section"
      >
        <div class="section-label">
          <span class="material-icons notranslate section-icon" translate="no" aria-hidden="true">{{ section.icon }}</span>
          {{ section.label }}
        </div>

        <div class="cards-grid" role="list">
          <button
            v-for="item in section.items"
            :key="item.route + item.label"
            class="nav-card"
            role="listitem"
            :aria-label="item.label + ': ' + item.desc"
            @click="router.push(item.route)"
          >
            <div class="card-icon-wrap" :style="{ '--card-accent': item.accent }">
              <span class="material-icons notranslate" translate="no" aria-hidden="true">{{ item.icon }}</span>
            </div>
            <div class="card-text">
              <span class="card-title">{{ item.label }}</span>
              <span class="card-desc">{{ item.desc }}</span>
            </div>
            <span class="material-icons notranslate card-chevron" translate="no" aria-hidden="true">chevron_right</span>
          </button>
        </div>
      </section>
    </div>
  </div>
</template>

<style scoped>
.admin-panel {
  padding: 1.5rem 1rem 7rem;
  max-width: 700px;
  margin: 0 auto;
}

/* ── Header ── */
.panel-header {
  text-align: center;
  padding: 1.5rem 0 2.5rem;
}

.header-badge {
  display: inline-flex;
  align-items: center;
  gap: 0.375rem;
  padding: 0.3rem 0.875rem;
  background: rgba(254, 231, 21, 0.08);
  color: var(--active-color);
  border: 1px solid rgba(254, 231, 21, 0.2);
  border-radius: 99px;
  font-size: 0.6875rem;
  font-weight: 800;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  margin-bottom: 1rem;
}

.header-badge .material-icons {
  font-size: 0.9375rem;
}

h1 {
  font-size: clamp(1.75rem, 5vw, 2.5rem);
  font-weight: 900;
  color: var(--text-primary);
  letter-spacing: -0.04em;
  margin: 0 0 0.25rem;
}

.header-sub {
  color: var(--text-secondary);
  font-size: 0.875rem;
  font-weight: 500;
  letter-spacing: 0.06em;
  margin: 0;
  text-transform: uppercase;
}

/* ── Sections ── */
.sections {
  display: flex;
  flex-direction: column;
  gap: 2rem;
}

.section {
  display: flex;
  flex-direction: column;
  gap: 0.625rem;
}

.section-label {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  font-size: 0.6875rem;
  font-weight: 800;
  text-transform: uppercase;
  letter-spacing: 0.1em;
  color: var(--text-secondary);
  padding: 0 0.25rem;
}

.section-icon {
  font-size: 0.9375rem;
  color: var(--active-color);
}

/* ── Cards ── */
.cards-grid {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.nav-card {
  display: flex;
  align-items: center;
  gap: 1rem;
  padding: 0.875rem 1rem;
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 1rem;
  cursor: pointer;
  text-align: left;
  width: 100%;
  transition: border-color 0.18s ease, background 0.18s ease, transform 0.18s ease;
  min-height: 64px;
}

.nav-card:focus-visible {
  outline: 2px solid var(--active-color);
  outline-offset: 2px;
}

@media (hover: hover) {
  .nav-card:hover {
    border-color: var(--card-accent, var(--active-color));
    background: color-mix(in srgb, var(--card-accent, var(--active-color)) 6%, var(--card-bg));
    transform: translateX(3px);
  }

  .nav-card:hover .card-chevron {
    color: var(--card-accent, var(--active-color));
    transform: translateX(3px);
  }

  .nav-card:hover .card-icon-wrap {
    background: var(--card-accent, var(--active-color));
    color: #101820;
  }
}

.nav-card:active {
  transform: scale(0.98);
}

.card-icon-wrap {
  width: 42px;
  height: 42px;
  border-radius: 10px;
  background: color-mix(in srgb, var(--card-accent, var(--active-color)) 12%, var(--bg-secondary));
  color: var(--card-accent, var(--active-color));
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  transition: background 0.18s ease, color 0.18s ease;
}

.card-icon-wrap .material-icons {
  font-size: 1.25rem;
}

.card-text {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 0.125rem;
}

.card-title {
  font-size: 0.9375rem;
  font-weight: 700;
  color: var(--text-primary);
  line-height: 1.2;
}

.card-desc {
  font-size: 0.8125rem;
  color: var(--text-secondary);
  font-weight: 500;
}

.card-chevron {
  font-size: 1.125rem;
  color: var(--text-secondary);
  flex-shrink: 0;
  transition: color 0.18s ease, transform 0.18s ease;
}

/* ── Desktop: 2-col grid ── */
@media (min-width: 560px) {
  .cards-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 0.625rem;
  }
}

@media (prefers-reduced-motion: reduce) {
  .nav-card,
  .card-chevron,
  .card-icon-wrap {
    transition: none;
  }
}
</style>
