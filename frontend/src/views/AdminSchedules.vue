<template>
  <div class="admin-schedules">
    <div class="glass-container">
      <div class="header">
        <button class="back-link" @click="router.push('/admin')">
          <span class="material-icons notranslate" translate="no">arrow_back</span>
          {{ t('schedules.admin.backToPanel') }}
        </button>
        <h1 class="premium-title">Gestión de Horarios</h1>
      </div>

      <!-- Route Selection -->
      <div class="selection-card glass-morphism">
        <div class="input-w-icon">
          <span class="material-icons notranslate" translate="no">route</span>
          <select v-model="selectedRouteId" @change="loadSchedules" class="premium-select">
            <option value="">{{ t('schedules.admin.selectRouteOption') }}</option>
            <option v-for="route in routes" :key="route.id" :value="route.id">
              {{ route.name }} ({{ route.origin_city }} &rarr; {{ route.destination_city }})
            </option>
          </select>
        </div>
      </div>

      <div v-if="selectedRouteId" class="schedules-content">

        <!-- Switcher de tier activo -->
        <div class="tier-switcher-card glass-morphism">
          <div class="tier-switcher-label">
            <span class="material-icons notranslate" translate="no">directions_bus</span>
            <span>{{ t('schedules.admin.activeFleet') }}</span>
          </div>
          <div class="tier-switcher">
            <button
              v-for="tier in TIERS"
              :key="tier.value"
              class="tier-btn"
              :class="{ 'tier-btn--active': currentRouteTier === tier.value }"
              :disabled="isSavingTier"
              @click="changeTier(tier.value)"
            >
              <span class="tier-bus-icons">{{ tier.icons }}</span>
              <span class="tier-btn-label">{{ tier.label }}</span>
            </button>
          </div>
          <p v-if="isSavingTier" class="tier-saving-msg">
            <span class="material-icons spin notranslate" translate="no" style="font-size:1rem">refresh</span>
            {{ t('schedules.admin.saving') }}
          </p>
        </div>

        <div class="actions-header">
          <h2 class="section-title">Horarios Configurados</h2>
          <button class="add-btn premium-btn" @click="showAddForm = true">
            <span class="material-icons notranslate" translate="no">add</span> {{ t('schedules.admin.newSchedule') }}
          </button>
        </div>

        <!-- Add/Edit form -->
        <Transition name="fade">
          <div v-if="showAddForm || editingSchedule" class="schedule-form-card glass-morphism active-border">
            <h3 class="form-title">{{ editingSchedule ? t('schedules.admin.editSchedule') : t('schedules.admin.addNewSchedule') }}</h3>
            <div class="form-grid">
              <div class="form-group">
                <label>{{ t('schedules.admin.departureTimeLabel') }}</label>
                <div class="input-wrapper">
                  <span class="material-icons notranslate" translate="no">schedule</span>
                  <input v-model="form.departure_time" type="time" required>
                </div>
              </div>
              <div class="form-group">
                <label>{{ t('schedules.admin.frequencyLabel') }}</label>
                <div class="input-wrapper">
                  <span class="material-icons notranslate" translate="no">update</span>
                  <input v-model.number="form.frequency_minutes" type="number" placeholder="30">
                </div>
              </div>
              <div class="form-group form-group--checks">
                <label>{{ t('schedules.admin.dayTypeLabel') }} <span class="label-hint">{{ t('schedules.admin.dayTypeHint') }}</span></label>
                <div class="day-type-checks">
                  <label v-for="opt in DAY_TYPE_OPTIONS" :key="opt.value" class="day-type-check">
                    <input
                      type="checkbox"
                      :value="opt.value"
                      v-model="form.schedule_types"
                      class="retro-checkbox"
                    >
                    <span class="material-icons notranslate day-type-icon" translate="no">{{ opt.icon }}</span>
                    {{ opt.label }}
                  </label>
                </div>
              </div>
              <div class="form-group">
                <label>{{ t('schedules.admin.fleetLabel') }}</label>
                <div class="input-wrapper">
                  <span class="material-icons notranslate" translate="no">directions_bus</span>
                  <select v-model="form.bus_tier">
                    <option value="full">{{ t('schedules.admin.fleetOptions.full') }}</option>
                    <option value="normal">{{ t('schedules.admin.fleetOptions.normal') }}</option>
                    <option value="reduced">{{ t('schedules.admin.fleetOptions.reduced') }}</option>
                  </select>
                </div>
              </div>
              <div class="form-group toggle-group">
                <label class="switch-label">
                  <span>{{ t('schedules.admin.publishedLabel') }}</span>
                  <input v-model="form.is_published" type="checkbox" class="retro-checkbox">
                </label>
              </div>
              <div class="form-group toggle-group">
                <label class="switch-label">
                  <span>{{ t('schedules.admin.activeLabel') }}</span>
                  <input v-model="form.is_active" type="checkbox" class="retro-checkbox">
                </label>
              </div>
            </div>
            <div class="form-actions">
              <button class="btn-secondary" @click="cancelForm">{{ t('schedules.admin.cancel') }}</button>
              <button class="btn-primary" @click="saveSchedule">{{ t('schedules.admin.saveSchedule') }}</button>
            </div>
          </div>
        </Transition>

        <!-- Schedules List -->
        <div class="schedules-list">
          <div v-if="isLoadingSchedules" class="loader-container">
            <span class="material-icons spin notranslate" translate="no">refresh</span>
            <p>{{ t('schedules.admin.loadingSchedules') }}</p>
          </div>
          <div v-else-if="schedules.length === 0" class="empty-state glass-morphism">
            <span class="material-icons notranslate" translate="no">event_busy</span>
            <p>{{ t('schedules.admin.noSchedulesForRoute') }}</p>
          </div>
          <div v-else class="grid-container">
            <div 
              v-for="schedule in sortedSchedules" 
              :key="schedule.id" 
              class="schedule-card-premium glass-morphism" 
              :class="{ 'draft-card': !schedule.is_published }"
            >
              <div class="card-left">
                <div class="time-display">{{ formatTo12Hour(schedule.departure_time) }}</div>
                <div class="tags-row">
                  <div
                    v-for="t in (schedule.schedule_type || 'weekday').split(',')"
                    :key="t"
                    class="type-tag"
                    :class="t.trim()"
                  >
                    {{ translateType(t.trim()) }}
                  </div>
                  <div class="type-tag tier-tag" :class="schedule.bus_tier">
                    {{ translateTier(schedule.bus_tier) }}
                  </div>
                </div>
              </div>
              
              <div class="card-right">
                <div class="status-indicator">
                  <span class="dot" :class="{ 'online': schedule.is_published }"></span>
                  {{ schedule.is_published ? t('schedules.admin.published') : t('schedules.admin.draft') }}
                </div>
                <div class="action-buttons">
                  <button class="icon-btn edit-btn" @click="editSchedule(schedule)" :title="t('schedules.admin.edit')">
                    <span class="material-icons notranslate" translate="no">edit</span>
                  </button>
                  <button class="icon-btn delete-btn" @click="handleDelete(schedule.id)" :title="t('schedules.admin.delete')">
                    <span class="material-icons notranslate" translate="no">delete</span>
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      
      <div v-else class="no-selection-state">
        <div class="icon-circle">
          <span class="material-icons notranslate" translate="no">list_alt</span>
        </div>
        <h3>{{ t('schedules.admin.dispatchTitle') }}</h3>
        <p>{{ t('schedules.admin.dispatchDesc') }}</p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { routesService } from '@/services/routesService'
import { schedulesService } from '@/services/schedulesService'
import { formatTo12Hour } from '@/utils/timeFormatter'
import type { BusTier } from '@/types'

const { t } = useI18n()

const DAY_TYPE_OPTIONS = computed(() => [
  { value: 'weekday', label: t('schedules.admin.dayTypes.weekday'), icon: 'work'        },
  { value: 'weekend', label: t('schedules.admin.dayTypes.weekend'), icon: 'weekend'     },
  { value: 'holiday', label: t('schedules.admin.dayTypes.holiday'), icon: 'celebration' },
])

const TIERS = computed((): { value: BusTier; label: string; icons: string }[] => [
  { value: 'full',    label: t('schedules.admin.tiers.full'),    icons: '🚌🚌🚌' },
  { value: 'normal',  label: t('schedules.admin.tiers.normal'),  icons: '🚌🚌' },
  { value: 'reduced', label: t('schedules.admin.tiers.reduced'), icons: '🚌' },
])

const router = useRouter()
const routes = ref<any[]>([])
const selectedRouteId = ref('')
const schedules = ref<any[]>([])
const showAddForm = ref(false)
const editingSchedule = ref<any>(null)
const isLoadingSchedules = ref(false)
const currentRouteTier = ref<BusTier>('full')
const isSavingTier = ref(false)

const form = ref({
  departure_time: '06:00',
  frequency_minutes: 30,
  schedule_types: ['weekday'] as string[],
  bus_tier: 'full' as BusTier,
  is_published: true,
  is_active: true
})

onMounted(async () => {
  try {
    const data = await routesService.getAllRoutes()
    routes.value = data || []
  } catch (e) {
    console.error('Error loading routes', e)
  }
})

const sortedSchedules = computed(() => {
  return [...schedules.value].sort((a, b) => a.departure_time.localeCompare(b.departure_time))
})

async function loadSchedules() {
  if (!selectedRouteId.value) {
    schedules.value = []
    return
  }
  isLoadingSchedules.value = true
  // Sync current tier from the selected route object
  const selectedRoute = routes.value.find((r: any) => r.id === selectedRouteId.value)
  currentRouteTier.value = (selectedRoute?.active_bus_tier as BusTier) ?? 'full'
  try {
    // Admin ve TODOS los horarios sin filtrar por tier ni published
    const data = await schedulesService.getRouteSchedules(selectedRouteId.value, false)
    schedules.value = data || []
  } catch (e) {
    console.error('Error loading schedules', e)
  } finally {
    isLoadingSchedules.value = false
  }
}

async function changeTier(tier: BusTier) {
  if (tier === currentRouteTier.value || isSavingTier.value) return
  isSavingTier.value = true
  try {
    await routesService.updateRouteTier(selectedRouteId.value, tier)
    currentRouteTier.value = tier
    // Actualizar la copia local en el array de rutas para consistencia
    const idx = routes.value.findIndex((r: any) => r.id === selectedRouteId.value)
    if (idx !== -1) routes.value[idx] = { ...routes.value[idx], active_bus_tier: tier }
  } catch (e) {
    console.error('Error cambiando tier:', e)
    alert(t('schedules.admin.errorChangingFleet'))
  } finally {
    isSavingTier.value = false
  }
}

function translateType(type: string) {
  const map: Record<string, string> = {
    'weekday': t('schedules.admin.dayTypes.weekday'),
    'weekend': t('schedules.admin.dayTypes.weekend'),
    'holiday': t('schedules.admin.dayTypes.holiday')
  }
  return map[type] || type
}

function translateTier(tier: string) {
  const tierLabels: Record<string, string> = {
    full:    t('schedules.admin.tiers.fullLabel'),
    normal:  t('schedules.admin.tiers.normal'),
    reduced: t('schedules.admin.tiers.reduced'),
  }
  return tierLabels[tier] ?? tier
}

function editSchedule(schedule: any) {
  editingSchedule.value = schedule
  form.value = {
    departure_time: schedule.departure_time,
    frequency_minutes: schedule.frequency_minutes,
    schedule_types: (schedule.schedule_type || 'weekday').split(',').map((t: string) => t.trim()),
    bus_tier: schedule.bus_tier ?? 'full',
    is_published: schedule.is_published,
    is_active: schedule.is_active
  }
  showAddForm.value = true
}

function cancelForm() {
  showAddForm.value = false
  editingSchedule.value = null
  resetForm()
}

function resetForm() {
  form.value = {
    departure_time: '06:00',
    frequency_minutes: 30,
    schedule_types: ['weekday'],
    bus_tier: 'full',
    is_published: true,
    is_active: true
  }
}

async function saveSchedule() {
  if (form.value.schedule_types.length === 0) {
    alert(t('schedules.admin.errorNoDayType'))
    return
  }
  const { schedule_types, ...rest } = form.value
  try {
    // schedule_type es un ENUM en la BD: solo admite un valor por fila.
    // Si se seleccionan varios tipos de día, se crea/actualiza una fila por cada uno.
    if (editingSchedule.value) {
      await schedulesService.updateSchedule(editingSchedule.value.id, { ...rest, schedule_type: schedule_types[0] })
      const remaining = schedule_types.slice(1)
      if (remaining.length > 0) {
        await schedulesService.createSchedules(
          remaining.map(scheduleType => ({ ...rest, schedule_type: scheduleType, route_id: selectedRouteId.value }))
        )
      }
    } else {
      await schedulesService.createSchedules(
        schedule_types.map(scheduleType => ({ ...rest, schedule_type: scheduleType, route_id: selectedRouteId.value }))
      )
    }
    await loadSchedules()
    cancelForm()
  } catch (e: any) {
    console.error('Save error details:', e)
    alert(t('schedules.admin.errorSaving') + (e?.message || 'Error de conexión con el servidor'))
  }
}

async function handleDelete(id: string) {
  if (!confirm(t('schedules.admin.confirmDelete'))) return
  try {
    await schedulesService.deleteSchedule(id)
    await loadSchedules()
  } catch (e: any) {
    console.error('Delete error:', e)
    alert(t('schedules.admin.errorDeleting') + (e?.message || t('schedules.admin.errorDeletingRecord')))
  }
}
</script>

<style scoped>
.admin-schedules {
  padding: 40px 20px;
  min-height: 100vh;
  background: var(--bg-primary);
}

.glass-container {
  max-width: 1000px;
  margin: 0 auto;
}

.header {
  display: flex;
  flex-direction: column;
  gap: 16px;
  margin-bottom: 32px;
}

.back-link {
  display: flex;
  align-items: center;
  gap: 8px;
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  color: var(--text-primary);
  padding: 8px 16px;
  border-radius: 12px;
  cursor: pointer;
  font-weight: 600;
  width: fit-content;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

@media (hover: hover) and (pointer: fine) {
  .back-link:hover {
    transform: translateX(-4px);
    background: var(--hover-bg);
    border-color: var(--active-color);
  }
}

.premium-title {
  font-size: 2.5rem;
  font-weight: 900;
  background: linear-gradient(135deg, #fee715 0%, #facc15 100%);
  -webkit-background-clip: text;
  background-clip: text;
  -webkit-text-fill-color: transparent;
  letter-spacing: -0.04em;
}

.glass-morphism {
  background: var(--card-bg);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid var(--border-color);
  border-radius: 20px;
  box-shadow: 0 8px 32px rgba(0,0,0,0.1);
}

.selection-card {
  padding: 24px;
  margin-bottom: 40px;
}

.input-w-icon {
  display: flex;
  align-items: center;
  gap: 12px;
  background: var(--bg-secondary);
  padding: 12px 16px;
  border-radius: 14px;
  border: 1px solid var(--border-color);
}

.input-w-icon .material-icons {
  color: var(--active-color);
}

.premium-select {
  flex: 1;
  background: transparent;
  border: none;
  color: var(--text-primary);
  font-size: 1.1rem;
  font-weight: 600;
  outline: none;
  cursor: pointer;
}

.premium-select option {
  background: var(--bg-primary, #1e1e2d);
  color: var(--text-primary, #ffffff);
}

.actions-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}

.section-title {
  font-size: 1.5rem;
  font-weight: 800;
  color: var(--text-primary);
}

.premium-btn {
  background: linear-gradient(135deg, #fee715 0%, #facc15 100%);
  color: #101820;
  border: none;
  padding: 12px 24px;
  border-radius: 14px;
  font-weight: 800;
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  box-shadow: 0 10px 20px rgba(254, 231, 21, 0.2);
}

@media (hover: hover) and (pointer: fine) {
  .premium-btn:hover {
    transform: translateY(-4px);
    box-shadow: 0 15px 30px rgba(254, 231, 21, 0.3);
  }
}

.schedule-form-card {
  padding: 32px;
  margin-bottom: 32px;
}

.active-border {
  border-color: var(--active-color);
}

.form-title {
  margin-bottom: 24px;
  font-size: 1.25rem;
  font-weight: 800;
}

.form-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 24px;
  margin-bottom: 32px;
}

.form-group label {
  display: block;
  font-size: 0.9rem;
  font-weight: 700;
  color: var(--text-secondary);
  margin-bottom: 8px;
}

.input-wrapper {
  display: flex;
  align-items: center;
  gap: 8px;
  background: var(--bg-secondary);
  padding: 10px 14px;
  border-radius: 10px;
  border: 1.5px solid var(--border-color);
}

.input-wrapper input, .input-wrapper select {
  background: transparent;
  border: none;
  color: var(--text-primary);
  font-weight: 600;
  width: 100%;
  outline: none;
}

.switch-label {
  display: flex;
  align-items: center;
  gap: 12px;
  cursor: pointer;
}

.retro-checkbox {
  width: 20px;
  height: 20px;
  accent-color: var(--active-color);
}

.form-actions {
  display: flex;
  justify-content: flex-end;
  gap: 16px;
}

.btn-primary {
  background: var(--active-color);
  color: #101820;
  border: none;
  padding: 12px 28px;
  border-radius: 12px;
  font-weight: 800;
  cursor: pointer;
}

.btn-secondary {
  background: var(--bg-secondary);
  color: var(--text-primary);
  border: 1px solid var(--border-color);
  padding: 12px 28px;
  border-radius: 12px;
  font-weight: 700;
  cursor: pointer;
}

.grid-container {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 16px;
}

.schedule-card-premium {
  padding: 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  transition: all 0.3s ease;
}

@media (hover: hover) and (pointer: fine) {
  .schedule-card-premium:hover {
    transform: scale(1.02);
    border-color: var(--active-color);
  }
}

.draft-card {
  opacity: 0.6;
  background: var(--bg-secondary);
}

.time-display {
  font-size: 1.75rem;
  font-weight: 900;
  color: var(--text-primary);
  margin-bottom: 8px;
}

.type-tag {
  font-size: 0.75rem;
  font-weight: 800;
  padding: 4px 10px;
  border-radius: 6px;
  display: inline-block;
}

.type-tag.weekday { background: rgba(52, 152, 219, 0.1); color: #3498db; }
.type-tag.weekend { background: rgba(155, 89, 182, 0.1); color: #9b59b2; }
.type-tag.holiday { background: rgba(231, 76, 60, 0.1); color: #e74c3c; }

.tags-row {
  display: flex;
  flex-wrap: wrap;
  gap: 4px;
}

.tier-tag.full    { background: rgba(34, 197, 94, 0.12);  color: #22c55e; }
.tier-tag.normal  { background: rgba(234, 179, 8, 0.12);  color: #eab308; }
.tier-tag.reduced { background: rgba(239, 68, 68, 0.12);  color: #ef4444; }

/* ── Tier switcher ── */
.tier-switcher-card {
  padding: 20px 24px;
  margin-bottom: 28px;
}

.tier-switcher-label {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 0.85rem;
  font-weight: 700;
  color: var(--text-secondary);
  margin-bottom: 14px;
}

.tier-switcher-label .material-icons { color: var(--active-color); font-size: 1.1rem; }

.tier-switcher {
  display: flex;
  gap: 8px;
}

.tier-btn {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  padding: 12px 10px;
  border-radius: 14px;
  border: 2px solid var(--border-color);
  background: var(--bg-secondary);
  color: var(--text-secondary);
  font-weight: 700;
  font-size: 0.8rem;
  cursor: pointer;
  transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
}

@media (hover: hover) and (pointer: fine) {
  .tier-btn:hover:not(:disabled) {
    border-color: var(--active-color);
    color: var(--text-primary);
  }
}

.tier-btn--active {
  border-color: var(--active-color);
  background: rgba(254, 231, 21, 0.08);
  color: var(--active-color);
  box-shadow: 0 0 16px rgba(254, 231, 21, 0.15);
}

.tier-btn:disabled { opacity: 0.5; cursor: not-allowed; }

.tier-bus-icons { font-size: 1.25rem; line-height: 1; }

.tier-btn-label { font-size: 0.75rem; font-weight: 800; text-transform: uppercase; letter-spacing: 0.04em; }

.tier-saving-msg {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-top: 10px;
  font-size: 0.8rem;
  color: var(--text-secondary);
  font-weight: 600;
}

.status-indicator {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 0.8rem;
  font-weight: 700;
  color: var(--text-secondary);
  margin-bottom: 12px;
  justify-content: flex-end;
}

.dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #95a5a6;
}

.dot.online {
  background: #2ecc71;
  box-shadow: 0 0 8px #2ecc71;
}

.action-buttons {
  display: flex;
  gap: 8px;
}

.icon-btn {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  border: 1px solid var(--border-color);
  background: var(--bg-secondary);
  color: var(--text-secondary);
  cursor: pointer;
  transition: all 0.2s;
}

@media (hover: hover) and (pointer: fine) {
  .edit-btn:hover { background: var(--hover-bg); color: var(--active-color); border-color: var(--active-color); }
  .delete-btn:hover { background: #fff0f0; color: #e74c3c; border-color: #ef4444; }
}

.no-selection-state {
  text-align: center;
  padding: 80px 40px;
}

.icon-circle {
  width: 100px;
  height: 100px;
  background: var(--bg-secondary);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 24px;
}

.icon-circle .material-icons {
  font-size: 3rem;
  color: var(--active-color);
  opacity: 0.5;
}

.no-selection-state h3 {
  font-size: 1.5rem;
  font-weight: 800;
  margin-bottom: 12px;
}

.no-selection-state p {
  color: var(--text-secondary);
  max-width: 400px;
  margin: 0 auto;
}

.loader-container {
  text-align: center;
  padding: 40px;
}

.spin {
  animation: spin 1s linear infinite;
  display: block;
  margin: 0 auto 12px;
  font-size: 2rem;
  color: var(--active-color);
}

@keyframes spin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

.fade-enter-active, .fade-leave-active { transition: opacity 0.3s; }
.fade-enter-from, .fade-leave-to { opacity: 0; }

/* ── Multi-select day type checkboxes ── */
.form-group--checks {
  grid-column: 1 / -1;
}

.label-hint {
  font-size: 0.75rem;
  font-weight: 600;
  color: var(--text-secondary);
  opacity: 0.7;
}

.day-type-checks {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-top: 4px;
}

.day-type-check {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 16px;
  background: var(--bg-secondary);
  border: 1.5px solid var(--border-color);
  border-radius: 12px;
  cursor: pointer;
  font-size: 0.9rem;
  font-weight: 700;
  color: var(--text-primary);
  transition: border-color 0.18s, background 0.18s;
  user-select: none;
}

@media (hover: hover) and (pointer: fine) {
  .day-type-check:hover {
    border-color: var(--active-color);
  }
}

.day-type-check:has(.retro-checkbox:checked) {
  border-color: var(--active-color);
  background: rgba(254, 231, 21, 0.07);
  color: var(--active-color);
}

.day-type-icon {
  font-size: 1.1rem;
}
</style>
