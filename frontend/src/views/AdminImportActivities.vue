<script setup lang="ts">
import { computed, ref } from 'vue'
import AdminPageHeader from '@/components/admin/AdminPageHeader.vue'
import { activityImportService, type ExtractedActivity, type NewActivity } from '@/services/activityImportService'

const CATEGORIES = ['Turismo', 'Aventura', 'Gastronomía', 'Cultura', 'Bienestar', 'Naturaleza']
const AREAS = ['Boquete', 'Alto Boquete', 'Dolega', 'David', 'Caldera', 'Chiriquí']
const DAYS = ['Domingo', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado']

interface Draft extends ExtractedActivity {
  key: number
  selected: boolean
  isDuplicate: boolean
  category: string
  area: string
  activity_type: 'once' | 'weekly'
  recurrence_day: number | null
}

const url = ref('')
const drafts = ref<Draft[]>([])
const isExtracting = ref(false)
const isSaving = ref(false)
const hasSearched = ref(false)
const message = ref({ text: '', type: '' as 'success' | 'error' | '' })

const today = new Date().toLocaleDateString('sv-SE') // YYYY-MM-DD local

const selected = computed(() => drafts.value.filter(d => d.selected))
const invalidCount = computed(() => selected.value.filter(d => problemOf(d)).length)

/** Motivo por el que una actividad no se vería en Discover, o cadena vacía */
function problemOf(d: Draft): string {
  if (!d.name.trim()) return 'Falta el nombre.'
  if (d.activity_type === 'weekly') {
    if (d.recurrence_day === null) return 'Elige el día de la semana.'
    return d.end_date && d.end_date < today ? 'La fecha de caducidad ya pasó.' : ''
  }
  if (!d.start_date) return 'Falta la fecha de inicio.'
  if (d.end_date && d.end_date < d.start_date) return 'La fecha de fin es anterior a la de inicio.'
  return (d.end_date || d.start_date) < today ? 'El evento ya pasó.' : ''
}

const normalize = (name: string) => name.trim().toLowerCase()

/** Intenta deducir el área a partir del lugar extraído */
function guessArea(location: string | null): string {
  // Los nombres largos primero: "Alto Boquete" antes que "Boquete"
  const byLength = [...AREAS].sort((a, b) => b.length - a.length)
  return byLength.find(area => location?.toLowerCase().includes(area.toLowerCase())) ?? 'Boquete'
}

async function extract() {
  if (isExtracting.value) return
  isExtracting.value = true
  hasSearched.value = false
  drafts.value = []
  message.value = { text: '', type: '' }

  try {
    const [found, existing] = await Promise.all([
      activityImportService.extract(url.value.trim()),
      activityImportService.getExisting(),
    ])
    const keyOf = (name: string, date?: string | null) => `${normalize(name)}|${date ?? ''}`
    const known = new Set(existing.map(e => keyOf(e.name, e.start_date)))

    drafts.value = found.map((item, key) => {
      const isDuplicate = known.has(keyOf(item.name, item.start_date))
      const draft: Draft = {
        ...item,
        key,
        selected: false,
        isDuplicate,
        category: 'Turismo',
        area: guessArea(item.location),
        activity_type: 'once',
        recurrence_day: null,
      }
      // Solo se preseleccionan las que ya están listas para publicar
      draft.selected = !isDuplicate && !problemOf(draft)
      return draft
    })
    hasSearched.value = true
  } catch (error: any) {
    message.value = { text: error.message, type: 'error' }
  } finally {
    isExtracting.value = false
  }
}

function toActivity(d: Draft): NewActivity {
  const isWeekly = d.activity_type === 'weekly'
  return {
    record_type: 'activity',
    name: d.name.trim(),
    description: d.description || null,
    category: d.category,
    area: d.area,
    address: d.location || null,
    supplier_name: d.organizer || null,
    image_url: d.image_url,
    website: d.link,
    activity_type: d.activity_type,
    start_date: isWeekly ? null : d.start_date || null,
    end_date: d.end_date || null,
    recurrence_day: isWeekly ? d.recurrence_day : null,
    start_time: d.start_time || null,
    end_time: d.end_time || null,
  }
}

async function save() {
  isSaving.value = true
  message.value = { text: '', type: '' }
  const approved = selected.value

  try {
    await activityImportService.save(approved.map(toActivity))
    const saved = new Set(approved.map(d => d.key))
    drafts.value = drafts.value.filter(d => !saved.has(d.key))
    hasSearched.value = false
    message.value = { text: `Actividades guardadas: ${approved.length}`, type: 'success' }
  } catch (error: any) {
    console.error('Error importando actividades:', error)
    message.value = { text: `No se pudo guardar: ${error.message}`, type: 'error' }
  } finally {
    isSaving.value = false
  }
}
</script>

<template>
  <div class="import-view">
    <AdminPageHeader title="Importar actividades" subtitle="Trae eventos desde una página web con AgentQL" />

    <div class="content">
      <form class="search" @submit.prevent="extract">
        <label for="import-url">Página con eventos o actividades</label>
        <div class="search-row">
          <input id="import-url" v-model="url" type="url" required placeholder="https://..." :disabled="isExtracting">
          <button type="submit" class="primary-btn" :disabled="isExtracting || isSaving">
            {{ isExtracting ? 'Extrayendo…' : 'Extraer' }}
          </button>
        </div>
        <p v-if="isExtracting" class="hint" role="status">Puede tardar hasta un minuto y medio.</p>
      </form>

      <p v-if="message.text" :class="['message', message.type]" role="status">{{ message.text }}</p>
      <p v-if="hasSearched && !drafts.length" class="hint">No se encontraron actividades en esa página.</p>

      <template v-if="drafts.length">
        <p class="hint">Revisa los datos antes de guardar: la extracción automática puede equivocarse.</p>

        <article v-for="d in drafts" :key="d.key" :class="['draft', { off: !d.selected }]">
          <div class="draft-top">
            <label class="pick">
              <input v-model="d.selected" type="checkbox">
              Importar
            </label>
            <span v-if="d.isDuplicate" class="tag">Ya existe</span>
            <a v-if="d.link" :href="d.link" target="_blank" rel="noopener noreferrer">Ver fuente</a>
          </div>

          <img v-if="d.image_url" :src="d.image_url" :alt="d.name" class="draft-img" loading="lazy">

          <label class="field">Nombre
            <input v-model="d.name" type="text">
          </label>
          <label class="field">Descripción
            <textarea v-model="d.description" rows="3"></textarea>
          </label>

          <div class="row">
            <label class="field">Categoría
              <select v-model="d.category">
                <option v-for="c in CATEGORIES" :key="c" :value="c">{{ c }}</option>
              </select>
            </label>
            <label class="field">Área
              <select v-model="d.area">
                <option v-for="a in AREAS" :key="a" :value="a">{{ a }}</option>
              </select>
            </label>
          </div>

          <div class="row">
            <label class="field">Frecuencia
              <select v-model="d.activity_type">
                <option value="once">Evento único</option>
                <option value="weekly">Cada semana</option>
              </select>
            </label>
            <label v-if="d.activity_type === 'once'" class="field">Fecha de inicio
              <input v-model="d.start_date" type="date">
            </label>
            <label v-else class="field">Día de la semana
              <select v-model="d.recurrence_day">
                <option v-for="(day, i) in DAYS" :key="day" :value="i">{{ day }}</option>
              </select>
            </label>
          </div>

          <div class="row">
            <label class="field">{{ d.activity_type === 'once' ? 'Fecha de fin' : 'Fecha de caducidad' }} (opcional)
              <input v-model="d.end_date" type="date">
            </label>
            <label class="field">Hora de inicio
              <input v-model="d.start_time" type="time">
            </label>
            <label class="field">Hora de fin
              <input v-model="d.end_time" type="time">
            </label>
          </div>

          <div class="row">
            <label class="field">Lugar
              <input v-model="d.location" type="text">
            </label>
            <label class="field">Organizador
              <input v-model="d.organizer" type="text">
            </label>
          </div>

          <p v-if="problemOf(d)" class="problem">{{ problemOf(d) }}</p>
        </article>

        <div class="save-bar">
          <p v-if="invalidCount" class="problem">Corrige o desmarca las actividades con avisos ({{ invalidCount }}).</p>
          <button type="button" class="primary-btn" :disabled="isSaving || !selected.length || invalidCount > 0" @click="save">
            {{ isSaving ? 'Guardando…' : `Guardar seleccionadas (${selected.length})` }}
          </button>
        </div>
      </template>
    </div>
  </div>
</template>

<style scoped>
.import-view {
  max-width: 700px;
  margin: 0 auto;
  padding-bottom: 7rem;
  color: var(--text-primary);
}

.content {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  padding: 0 1rem;
}

.search,
.field {
  display: flex;
  flex-direction: column;
  gap: 0.375rem;
  font-size: 0.8125rem;
  font-weight: 700;
  color: var(--text-secondary);
}

.search-row {
  display: flex;
  gap: 0.5rem;
  flex-wrap: wrap;
}

.search-row input {
  flex: 1 1 220px;
}

input:not([type='checkbox']),
select,
textarea {
  width: 100%;
  min-width: 0;
  min-height: 44px;
  padding: 0.625rem 0.75rem;
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 0.75rem;
  color: var(--text-primary);
  font: inherit;
  font-size: 1rem; /* evita el zoom automático en móviles */
  font-weight: 500;
}

input:focus-visible,
select:focus-visible,
textarea:focus-visible,
button:focus-visible {
  outline: 2px solid var(--accent-text);
  outline-offset: 2px;
}

.primary-btn {
  min-height: 44px;
  padding: 0.625rem 1.25rem;
  background: #fee715;
  color: #101820;
  border: none;
  border-radius: 0.75rem;
  font-weight: 800;
  cursor: pointer;
}

.primary-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.hint {
  margin: 0;
  font-size: 0.8125rem;
  font-weight: 500;
  color: var(--text-secondary);
}

.message {
  margin: 0;
  font-weight: 700;
}

.message.success { color: #16a34a; }
.message.error,
.problem { color: #ef4444; }

.problem {
  margin: 0;
  font-size: 0.8125rem;
  font-weight: 700;
}

.draft {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  padding: 1rem;
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 1rem;
}

.draft.off {
  border-style: dashed;
}

.draft-top {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  font-size: 0.8125rem;
}

.draft-top a {
  margin-left: auto;
  color: var(--accent-text);
  font-weight: 700;
}

.pick {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  min-height: 32px;
  font-weight: 800;
  cursor: pointer;
}

.pick input {
  width: 18px;
  height: 18px;
}

.tag {
  padding: 0.2rem 0.625rem;
  border: 1px solid var(--border-color);
  border-radius: 99px;
  color: var(--text-secondary);
  font-weight: 700;
}

.draft-img {
  width: 100%;
  max-height: 180px;
  object-fit: cover;
  border-radius: 0.75rem;
}

.row {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 0.75rem;
}

.save-bar {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}
</style>
