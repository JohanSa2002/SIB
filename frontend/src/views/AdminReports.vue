<template>
  <div class="admin-reports">
    <AdminPageHeader title="Reportes" subtitle="Incidencias de usuarios" />

    <!-- Loading -->
    <div v-if="isLoading" class="state-center" aria-busy="true" aria-label="Cargando reportes">
      <LoadingBranded message="Cargando reportes..." icon="assignment" />
    </div>

    <!-- Has reports -->
    <div v-else-if="reports.length > 0" class="reports-wrap">
      <!-- Stats -->
      <div class="stats-row" role="region" aria-label="Resumen de reportes">
        <div class="stat-card">
          <span class="stat-val">{{ reports.length }}</span>
          <span class="stat-label">Total</span>
        </div>
        <div class="stat-card stat-card--warn">
          <span class="stat-val">{{ pending }}</span>
          <span class="stat-label">Pendientes</span>
        </div>
        <div class="stat-card stat-card--ok">
          <span class="stat-val">{{ resolved }}</span>
          <span class="stat-label">Resueltos</span>
        </div>
      </div>

      <!-- Report list -->
      <ul class="report-list" aria-label="Lista de reportes">
        <li
          v-for="report in sortedReports"
          :key="report.id"
          class="report-card"
          :class="`report-card--${report.status}`"
        >
          <div class="report-top">
            <div class="report-user">
              <span class="material-icons notranslate icon-filled user-avatar" translate="no" aria-hidden="true">account_circle</span>
              <div>
                <p class="user-name">{{ report.user_name || 'Usuario anónimo' }}</p>
                <time class="report-date" :datetime="report.created_at">{{ formatDate(report.created_at) }}</time>
              </div>
            </div>
            <span class="status-badge" :class="`status-badge--${report.status}`" :aria-label="`Estado: ${statusDisplay(report.status)}`">
              {{ statusDisplay(report.status) }}
            </span>
          </div>

          <p class="report-msg">{{ report.message }}</p>

          <div class="report-actions">
            <button
              v-if="report.status === 'pending'"
              class="action-btn action-btn--resolve"
              @click="handleUpdateStatus(report.id, 'resolved')"
            >
              <span class="material-icons notranslate" translate="no" aria-hidden="true">check_circle</span>
              Marcar resuelto
            </button>
            <button
              v-else-if="report.status === 'resolved'"
              class="action-btn action-btn--archive"
              @click="handleUpdateStatus(report.id, 'archived')"
            >
              <span class="material-icons notranslate" translate="no" aria-hidden="true">archive</span>
              Archivar
            </button>
          </div>
        </li>
      </ul>
    </div>

    <!-- Empty -->
    <div v-else class="state-center" role="status">
      <span class="material-icons notranslate empty-icon" translate="no" aria-hidden="true">mark_email_read</span>
      <p class="empty-title">Sin reportes pendientes</p>
      <p class="empty-sub">Todo está en orden por ahora.</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { reportsService, type Report } from '@/services/reportsService'
import LoadingBranded from '@/components/common/LoadingBranded.vue'
import AdminPageHeader from '@/components/admin/AdminPageHeader.vue'

const reports = ref<Report[]>([])
const isLoading = ref(true)

const sortedReports = computed(() =>
  [...reports.value].sort((a, b) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime())
)

const pending = computed(() => reports.value.filter(r => r.status === 'pending').length)
const resolved = computed(() => reports.value.filter(r => r.status === 'resolved').length)

onMounted(fetchReports)

async function fetchReports() {
  isLoading.value = true
  try {
    reports.value = (await reportsService.getReports()) || []
  } catch (e) {
    console.error('Error fetching reports:', e)
  } finally {
    isLoading.value = false
  }
}

async function handleUpdateStatus(id: string, status: string) {
  try {
    await reportsService.updateReportStatus(id, status)
    await fetchReports()
  } catch {
    alert('Error al actualizar el reporte')
  }
}

function formatDate(dateStr: string) {
  return new Date(dateStr).toLocaleString('es-ES', {
    day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit'
  })
}

function statusDisplay(status: string) {
  const m: Record<string, string> = { pending: 'Pendiente', resolved: 'Resuelto', archived: 'Archivado' }
  return m[status] || status
}
</script>

<style scoped>
.admin-reports {
  padding-bottom: 5rem;
}

/* States */
.state-center {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 4rem 1.5rem;
  gap: 0.75rem;
  text-align: center;
  color: var(--text-secondary);
}

.empty-icon {
  font-size: 3rem;
  opacity: 0.35;
}

.empty-title {
  font-size: 1rem;
  font-weight: 700;
  color: var(--text-primary);
  margin: 0;
}

.empty-sub {
  font-size: 0.875rem;
  margin: 0;
}

/* Reports wrap */
.reports-wrap {
  padding: 0 1rem;
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}

/* Stats row */
.stats-row {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 0.625rem;
}

.stat-card {
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 1rem;
  padding: 0.875rem 1rem;
  display: flex;
  flex-direction: column;
  gap: 0.125rem;
}

.stat-card--warn {
  border-color: rgba(251, 146, 60, 0.3);
  background: rgba(251, 146, 60, 0.05);
}

.stat-card--ok {
  border-color: rgba(52, 211, 153, 0.3);
  background: rgba(52, 211, 153, 0.05);
}

.stat-val {
  font-size: 1.75rem;
  font-weight: 900;
  color: var(--text-primary);
  letter-spacing: -0.03em;
  line-height: 1;
}

.stat-card--warn .stat-val { color: #fb923c; }
.stat-card--ok .stat-val { color: #34d399; }

.stat-label {
  font-size: 0.6875rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-secondary);
}

/* Report list */
.report-list {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.report-card {
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 1.125rem;
  padding: 1rem;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  transition: border-color 0.15s ease;
}

.report-card--pending {
  border-left: 3px solid #fb923c;
}

.report-card--resolved {
  border-left: 3px solid #34d399;
}

.report-card--archived {
  opacity: 0.6;
}

.report-top {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 0.75rem;
}

.report-user {
  display: flex;
  align-items: center;
  gap: 0.625rem;
}

.user-avatar {
  font-size: 2rem;
  color: var(--text-secondary);
}

.user-name {
  font-size: 0.9375rem;
  font-weight: 700;
  color: var(--text-primary);
  margin: 0 0 0.125rem;
}

.report-date {
  font-size: 0.75rem;
  color: var(--text-secondary);
  font-weight: 500;
}

/* Status badges */
.status-badge {
  padding: 0.2rem 0.625rem;
  border-radius: 99px;
  font-size: 0.6875rem;
  font-weight: 800;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  flex-shrink: 0;
}

.status-badge--pending {
  background: rgba(251, 146, 60, 0.12);
  color: #fb923c;
}

.status-badge--resolved {
  background: rgba(52, 211, 153, 0.12);
  color: #34d399;
}

.status-badge--archived {
  background: var(--bg-secondary);
  color: var(--text-secondary);
}

.report-msg {
  font-size: 0.9375rem;
  color: var(--text-primary);
  line-height: 1.6;
  margin: 0;
}

.report-actions {
  display: flex;
  justify-content: flex-end;
}

.action-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.375rem;
  padding: 0.5rem 1rem;
  border-radius: 99px;
  font-size: 0.8125rem;
  font-weight: 700;
  cursor: pointer;
  min-height: 36px;
  transition: transform 0.15s ease, box-shadow 0.15s ease;
}

.action-btn:focus-visible {
  outline: 2px solid var(--active-color);
  outline-offset: 2px;
}

.action-btn .material-icons {
  font-size: 1rem;
}

.action-btn--resolve {
  background: var(--active-color);
  color: #101820;
  border: none;
}

@media (hover: hover) {
  .action-btn--resolve:hover {
    box-shadow: 0 4px 12px rgba(254, 231, 21, 0.3);
    transform: translateY(-1px);
  }
}

.action-btn--archive {
  background: transparent;
  border: 1.5px solid var(--border-color);
  color: var(--text-secondary);
}

@media (hover: hover) {
  .action-btn--archive:hover {
    border-color: var(--text-secondary);
    color: var(--text-primary);
  }
}

@media (prefers-reduced-motion: reduce) {
  .report-card,
  .action-btn {
    transition: none;
  }
}
</style>
