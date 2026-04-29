<script setup lang="ts">
import { ref, onMounted, computed } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import { businessService } from '@/services/businessService';
import type { Business } from '@/types';
import { useAuthStore } from '@/stores/auth';
import imageCompression from 'browser-image-compression';

async function compressImage(file: File) {
  const options = {
    maxSizeMB: 0.5,
    maxWidthOrHeight: 1200,
    useWebWorker: true,
    fileType: 'image/webp'
  };
  try {
    return await imageCompression(file, options);
  } catch (err) {
    console.error('Error compressing image', err);
    return file; // fallback to original
  }
}

const router = useRouter();
const route = useRoute();
const authStore = useAuthStore();
const isLoading = ref(false);
const isEditing = ref(false);
const showMessage = ref({ text: '', type: '' as 'success' | 'error' | '' });
const parentOptions = ref<any[]>([]);

const selectedFile = ref<File | null>(null);
const selectedFileName = ref('');
const selectedVideoFile = ref<File | null>(null);
const selectedVideoName = ref('');
const previewVideoUrl = ref('');

// Gallery de imágenes
const galleryFiles = ref<File[]>([]); // archivos nuevos seleccionados
const galleryPreviews = ref<string[]>([]); // previews locales URL.createObjectURL

// Business state
const businessForm = ref<Partial<Business>>({
  record_type: 'activity',
  name: '',
  name_en: '',
  address: '',
  phone: '',
  image_url: '',
  social_media: '',
  category: 'Turismo',
  area: 'Boquete',
  description: '',
  description_en: '',
  website: '',
  schedule: '',
  whatsapp: '',
  facebook: '',
  video_url: '',
  supplier_name: '',
  supplier_description: '',
  supplier_description_en: '',
  is_featured: false,
  parent_business_id: null,
  gallery_images: [],
  activity_type: 'once',
  start_date: null,
  end_date: null,
  recurrence_day: null,
  start_time: null,
  end_time: null
});

const previewImageUrl = ref('https://images.unsplash.com/photo-1555396273-367ea4eb4db5?q=80&w=2074&auto=format&fit=crop');

onMounted(async () => {
    try {
        const allBiz = await businessService.getAllBusinesses();
        const routeId = route.params.id as string;
        parentOptions.value = allBiz.filter(b => b.id !== routeId);
    } catch (e) {}

    const id = route.params.id as string;
    if (id && id !== 'new') {
        isEditing.value = true;
        try {
            isLoading.value = true;
            const data = await businessService.getBusiness(id);
            businessForm.value = { ...data };
            if (data.image_url) {
                previewImageUrl.value = data.image_url;
            }
            if (data.video_url) {
                previewVideoUrl.value = data.video_url;
            }
            // Cargar URLs existentes de galeria como previews
            if (data.gallery_images?.length) {
                galleryPreviews.value = [...data.gallery_images];
            }
        } catch (e) {
            console.error(e);
            showMessage.value = { text: 'Error cargando actividad', type: 'error' };
        } finally {
            isLoading.value = false;
        }
    }
});

function handleImageChange(event: Event) {
  const input = event.target as HTMLInputElement;
  if (input.files && input.files[0]) {
    const file = input.files[0];
    selectedFile.value = file;
    selectedFileName.value = file.name;
    const reader = new FileReader();
    reader.onload = (e) => { previewImageUrl.value = e.target?.result as string; };
    reader.readAsDataURL(file);
  }
}

function handleVideoChange(event: Event) {
  const input = event.target as HTMLInputElement;
  if (input.files && input.files[0]) {
    const file = input.files[0];
    if (file.size > 15 * 1024 * 1024) {
      showMessage.value = { text: 'El video excede los 15MB permitidos.', type: 'error' };
      return;
    }
    selectedVideoFile.value = file;
    selectedVideoName.value = file.name;
    if (previewVideoUrl.value && previewVideoUrl.value.startsWith('blob:')) {
      URL.revokeObjectURL(previewVideoUrl.value);
    }
    previewVideoUrl.value = URL.createObjectURL(file);
  }
}

function handleGalleryFiles(event: Event) {
  const input = event.target as HTMLInputElement;
  if (!input.files) return;
  const newFiles = Array.from(input.files);
  newFiles.forEach(file => {
    galleryFiles.value.push(file);
    galleryPreviews.value.push(URL.createObjectURL(file));
  });
  // Reset input so same file can be re-picked
  input.value = '';
}

function removeGalleryItem(index: number) {
  const preview = galleryPreviews.value[index];
  if (!preview) return;
  if (preview.startsWith('blob:')) {
    URL.revokeObjectURL(preview);
    const existingCount = (businessForm.value.gallery_images ?? []).length;
    const fileIndex = index - existingCount;
    if (fileIndex >= 0) galleryFiles.value.splice(fileIndex, 1);
  } else {
    businessForm.value.gallery_images = (businessForm.value.gallery_images ?? []).filter((_, i) => i !== index);
  }
  galleryPreviews.value.splice(index, 1);
}

async function saveBusiness() {
  isLoading.value = true;
  showMessage.value = { text: '', type: '' };
  
  try {
    const formData = new FormData();
    formData.append('record_type', businessForm.value.record_type || 'activity');
    formData.append('name', businessForm.value.name || '');
    formData.append('name_en', businessForm.value.name_en || '');
    formData.append('category', businessForm.value.category || 'Restaurante');
    formData.append('address', businessForm.value.address || '');
    formData.append('phone', businessForm.value.phone || '');
    formData.append('area', businessForm.value.area || 'Boquete');
    formData.append('description', businessForm.value.description || '');
    formData.append('description_en', businessForm.value.description_en || '');
    formData.append('website', businessForm.value.website || '');
    formData.append('schedule', businessForm.value.schedule || '');
    formData.append('whatsapp', businessForm.value.whatsapp || '');
    formData.append('instagram', businessForm.value.instagram || '');
    formData.append('supplier_name', businessForm.value.supplier_name || '');
    formData.append('supplier_description', businessForm.value.supplier_description || '');
    formData.append('supplier_description_en', businessForm.value.supplier_description_en || '');
    formData.append('is_featured', String(businessForm.value.is_featured === true));
    
    if (businessForm.value.parent_business_id) {
        formData.append('parent_business_id', businessForm.value.parent_business_id);
    } else {
        formData.append('parent_business_id', 'null');
    }

    if (businessForm.value.record_type === 'activity') {
        formData.append('activity_type', businessForm.value.activity_type || 'once');
        formData.append('start_time', businessForm.value.start_time || '');
        formData.append('end_time', businessForm.value.end_time || '');
        if (businessForm.value.activity_type === 'once') {
            formData.append('start_date', businessForm.value.start_date || '');
            formData.append('end_date', businessForm.value.end_date || '');
            formData.append('recurrence_day', '');
        } else {
            formData.append('recurrence_day', String(businessForm.value.recurrence_day ?? ''));
            formData.append('end_date', businessForm.value.end_date || '');
            formData.append('start_date', '');
        }
    }

    if (businessForm.value.gallery_images?.length) {
      formData.append('gallery_images', JSON.stringify(businessForm.value.gallery_images));
    }

    // Subir archivos nuevos de galeria a Supabase Storage
    if (galleryFiles.value.length > 0) {
      const uploadedUrls: string[] = [];
      for (const gFile of galleryFiles.value) {
        const compressedFile = await compressImage(gFile) as File;
        const url = await businessService.uploadImage(compressedFile);
        uploadedUrls.push(url);
      }
      // Combinar las URL existentes ya serializadas + las nuevas subidas
      const existing: string[] = businessForm.value.gallery_images ?? [];
      formData.set('gallery_images', JSON.stringify([...existing, ...uploadedUrls]));
    }

    if (selectedFile.value) {
      const compressedMain = await compressImage(selectedFile.value) as File;
      formData.append('image', compressedMain);
    }

    if (selectedVideoFile.value) {
      formData.append('video', selectedVideoFile.value);
    }

    if (isEditing.value && businessForm.value.id) {
        await businessService.updateBusiness(businessForm.value.id, formData);
    } else {
        await businessService.createBusiness(formData);
    }

    showMessage.value = { text: '¡Negocio Guardado Exitosamente!', type: 'success' };
    setTimeout(() => {
        router.push('/promoter');
    }, 2000);
  } catch (error: any) {
    console.error('Error saving business:', error);
    showMessage.value = { text: 'Error al guardar. Intenta de nuevo.', type: 'error' };
  } finally {
    isLoading.value = false;
  }
}

const CATEGORY_EMOJI: Record<string, string> = {
  'Restaurante': '🍽️', 'Hotel': '🏨', 'Café': '☕',
  'Comercio': '🏪', 'Turismo': '🌄', 'Bebidas': '🍹',
  'Actividades de Hoy': '📅',
}
const catEmoji = computed(() => CATEGORY_EMOJI[businessForm.value.category || ''] || '📍');
</script>

<template>
  <div class="admin-editor-view">
    <div class="nexus-admin-header">
      <button class="back-btn" @click="router.back()">
        <span class="material-icons notranslate" translate="no">arrow_back</span>
      </button>
      <h1>{{ isEditing ? 'Editor' : 'Nuevo Registro' }}</h1>
    </div>

    <div class="admin-grid-layout">
      <!-- FORM PANEL -->
      <section class="form-panel nexus-glass">
        <div class="section-title">
          <span class="material-icons notranslate" translate="no">storefront</span>
          <h2>{{ businessForm.record_type === 'business' ? 'Datos del Negocio' : 'Datos de la Actividad' }}</h2>
        </div>

        <div class="nexus-form">

          <!-- TIPO DE REGISTRO -->
          <div class="form-group" style="margin-bottom: 16px;">
            <label style="display:block; margin-bottom:8px; font-weight:600;">Tipo de registro *</label>
            <div style="display:flex; gap:12px;">
              <label style="display:flex; align-items:center; gap:6px; cursor:pointer; color:white;">
                <input type="radio" v-model="businessForm.record_type" value="activity" style="width:16px;height:16px;">
                🎯 Actividad
              </label>
              <label style="display:flex; align-items:center; gap:6px; cursor:pointer; color:white;">
                <input type="radio" v-model="businessForm.record_type" value="business" style="width:16px;height:16px;">
                🏪 Negocio
              </label>
            </div>
            <p style="font-size:0.72rem; color:#94a3b8; margin-top:6px;">
              <strong>Actividad:</strong> aparece en Discover (tour, clase, evento, experiencia). &nbsp;
              <strong>Negocio:</strong> lugar permanente (restaurante, hotel, tienda) al que se vinculan actividades.
            </p>
          </div>

          <div class="form-group grid-row">
            <div class="input-box">
              <label>{{ businessForm.record_type === 'business' ? 'Nombre del Negocio *' : 'Nombre de la Actividad *' }}</label>
              <input v-model="businessForm.name" type="text" placeholder="Ej: Tour Gastronómico / Restaurante La Casona" required>
            </div>
            <div class="input-box">
              <label>Name (English)</label>
              <input v-model="businessForm.name_en" type="text" placeholder="E.g.: Gastronomic Tour / La Casona Restaurant">
            </div>
          </div>

          <div class="form-group grid-row">
            <div class="input-box">
              <label>Imagen de Portada</label>
              <div class="file-upload-wrapper">
                <input type="file" @change="handleImageChange" accept="image/*" id="file-input">
                <label for="file-input" class="file-label">
                  <span class="material-icons notranslate" translate="no">cloud_upload</span>
                  {{ selectedFileName || 'SELECCIONAR FOTO' }}
                </label>
              </div>
            </div>
            <div class="input-box">
              <label>Clip de Video (10-15s)</label>
              <div class="file-upload-wrapper">
                <input type="file" @change="handleVideoChange" accept="video/*" id="video-input">
                <label for="video-input" class="file-label" style="background:rgba(254,231,21,0.05)!important; border-color:rgba(254,231,21,0.3)!important;">
                  <span class="material-icons notranslate" translate="no">videocam</span>
                  {{ selectedVideoName || 'SELECCIONAR VIDEO' }}
                </label>
              </div>
            </div>
          </div>
          <p style="font-size: 0.7rem; color: #94a3b8; margin-top: 2px;">
            💡 <strong>Recomendación:</strong> Imagen 800x600px. Video MP4/WebM máx 15MB.
          </p>

          <div class="form-group grid-row">
            <div class="input-box">
              <label>Categoría</label>
              <select v-model="businessForm.category" class="nexus-select">
                <template v-if="businessForm.record_type === 'business'">
                  <option value="Restaurante">Restaurante</option>
                  <option value="Hotel">Hotel</option>
                  <option value="Café">Café</option>
                  <option value="Bebidas">Bar / Bebidas</option>
                  <option value="Comercio">Comercio</option>
                </template>
                <template v-else>
                  <option value="Turismo">Turismo</option>
                  <option value="Aventura">Aventura</option>
                  <option value="Gastronomía">Gastronomía</option>
                  <option value="Cultura">Cultura</option>
                  <option value="Bienestar">Bienestar</option>
                  <option value="Naturaleza">Naturaleza</option>
                </template>
              </select>
            </div>
            <div class="input-box">
              <label>Área / Región</label>
              <select v-model="businessForm.area" class="nexus-select">
                <option value="Boquete">Boquete</option>
                <option value="Alto Boquete">Alto Boquete</option>
                <option value="Dolega">Dolega</option>
                <option value="David">David</option>
                <option value="Caldera">Caldera</option>
                <option value="Chiriquí">Chiriquí</option>
              </select>
            </div>
          </div>
          
          <div class="form-group checkbox-box" style="margin-top:-8px; margin-bottom:16px;">
             <label style="display:flex; align-items:center; cursor:pointer;" class="text-white">
               <input type="checkbox" v-model="businessForm.is_featured" style="margin-right: 8px; width: 18px; height: 18px;">
               ⭐ {{ businessForm.record_type === 'business' ? 'Negocio' : 'Actividad' }} Destacado (Premium)
             </label>
             <p style="font-size: 0.75rem; color: #94a3b8; margin-top: 4px; margin-left: 26px;">
               Aparecerá como primera recomendación en la sección Discover y destacada en el mapa principal.
             </p>
          </div>

          <!-- FECHAS (solo actividades) -->
          <div v-if="businessForm.record_type === 'activity'" class="form-group" style="margin-bottom:16px;">
            <label style="display:block; margin-bottom:8px; font-weight:600;">Tipo de frecuencia</label>
            <div style="display:flex; gap:12px; margin-bottom:12px;">
              <label style="display:flex; align-items:center; gap:6px; cursor:pointer; color:white;">
                <input type="radio" v-model="businessForm.activity_type" value="once" style="width:16px;height:16px;">
                🗓️ Evento único
              </label>
              <label style="display:flex; align-items:center; gap:6px; cursor:pointer; color:white;">
                <input type="radio" v-model="businessForm.activity_type" value="weekly" style="width:16px;height:16px;">
                🔁 Se repite cada semana
              </label>
            </div>

            <!-- Evento único -->
            <div v-if="businessForm.activity_type === 'once'" class="grid-row">
              <div class="input-box">
                <label>📅 Fecha de inicio</label>
                <input v-model="businessForm.start_date" type="date" class="nexus-input">
              </div>
              <div class="input-box">
                <label>📅 Fecha de fin <span style="color:#94a3b8; font-weight:400;">(opcional)</span></label>
                <input v-model="businessForm.end_date" type="date" class="nexus-input">
              </div>
            </div>

            <!-- Repetición semanal -->
            <div v-if="businessForm.activity_type === 'weekly'" class="grid-row">
              <div class="input-box">
                <label>📆 Día de la semana</label>
                <select v-model="businessForm.recurrence_day" class="nexus-select">
                  <option :value="0">Domingo</option>
                  <option :value="1">Lunes</option>
                  <option :value="2">Martes</option>
                  <option :value="3">Miércoles</option>
                  <option :value="4">Jueves</option>
                  <option :value="5">Viernes</option>
                  <option :value="6">Sábado</option>
                </select>
              </div>
              <div class="input-box">
                <label>📅 Fecha de caducidad <span style="color:#94a3b8; font-weight:400;">(opcional)</span></label>
                <input v-model="businessForm.end_date" type="date" class="nexus-input">
              </div>
            </div>

            <!-- Hora (aplica a ambos tipos) -->
            <div class="grid-row" style="margin-top:12px;">
              <div class="input-box">
                <label>🕐 Hora de inicio <span style="color:#94a3b8; font-weight:400;">(opcional)</span></label>
                <input v-model="businessForm.start_time" type="time" class="nexus-input">
              </div>
              <div class="input-box">
                <label>🕐 Hora de fin <span style="color:#94a3b8; font-weight:400;">(opcional)</span></label>
                <input v-model="businessForm.end_time" type="time" class="nexus-input">
              </div>
            </div>
          </div>

          <div class="form-group">
            <label>{{ businessForm.record_type === 'business' ? 'Descripción del Negocio' : 'Descripción de la Actividad' }}</label>
            <textarea
              v-model="businessForm.description"
              placeholder="Describe el ambiente, la especialidad, qué lo hace único..."
              rows="3"
              class="nexus-textarea"
            ></textarea>
          </div>

          <div class="form-group">
            <label>Description (English)</label>
            <textarea
              v-model="businessForm.description_en"
              placeholder="Describe the atmosphere, specialty, what makes it unique..."
              rows="3"
              class="nexus-textarea"
            ></textarea>
          </div>

          <template v-if="businessForm.record_type === 'business'">
            <div class="form-group grid-row">
              <div class="input-box">
                <label>Horario de Atención</label>
                <input v-model="businessForm.schedule" type="text" placeholder="Ej: Lun-Sáb 8am-10pm">
              </div>
              <div class="input-box">
                <label>Teléfono Fijo</label>
                <input v-model="businessForm.phone" type="text" placeholder="+507 720-0000">
              </div>
            </div>
            <div class="form-group">
              <label>Dirección Física</label>
              <input v-model="businessForm.address" type="text" placeholder="Ej: Calle Principal #123">
            </div>
          </template>

          <!-- ACTIVIDAD: Proveedor / Negocio relacionado -->
          <template v-if="businessForm.record_type === 'activity'">
            <div class="form-section-label mt-4">Detalles del Proveedor / Operador</div>

            <div class="form-group" style="margin-top: 12px;">
              <label>Negocio relacionado (Opcional)</label>
              <select v-model="businessForm.parent_business_id" class="nexus-select">
                <option :value="null">-- Sin negocio asociado --</option>
                <option v-for="biz in parentOptions.filter(b => b.record_type === 'business')" :key="biz.id" :value="biz.id">
                  {{ biz.name }} ({{ biz.category }})
                </option>
              </select>
              <p style="font-size: 0.75rem; color: #94a3b8; margin-top: 4px;">Vincula esta actividad a un negocio existente. El usuario podrá navegar al negocio desde la actividad.</p>
            </div>

            <div class="form-group grid-row" style="margin-top: 12px;">
              <div class="input-box">
                <label>Nombre del Operador / Empresa</label>
                <input v-model="businessForm.supplier_name" type="text" placeholder="Ej: Panama Tours S.A.">
              </div>
              <div class="input-box">
                <label>Página Web</label>
                <input v-model="businessForm.website" type="text" placeholder="https://">
              </div>
            </div>

            <div class="form-group" style="margin-bottom: 12px;">
              <label>Quiénes Somos (Información del Proveedor)</label>
              <textarea v-model="businessForm.supplier_description" placeholder="Habla sobre la experiencia de la empresa que ofrece el servicio..." rows="2" class="nexus-textarea"></textarea>
            </div>

            <div class="form-group" style="margin-bottom: 12px;">
              <label>About Us (English)</label>
              <textarea v-model="businessForm.supplier_description_en" placeholder="Tell us about the experience of the company offering the service..." rows="2" class="nexus-textarea"></textarea>
            </div>
          </template>

          <!-- CONTACTO (compartido) -->
          <div class="form-section-label mt-4">Contacto</div>
          <div class="form-group grid-row" style="margin-top: 12px;">
            <div class="input-box">
              <label>WhatsApp (Sin +)</label>
              <div class="whatsapp-input">
                <span class="prefix">+</span>
                <input v-model="businessForm.whatsapp" type="text" placeholder="50760000000">
              </div>
            </div>
            <div class="input-box">
              <label>Instagram (@usuario)</label>
              <input v-model="businessForm.instagram" type="text" placeholder="@usuario">
            </div>
          </div>
          <div v-if="businessForm.record_type === 'business'" class="form-group grid-row">
            <div class="input-box">
              <label>Facebook</label>
              <input v-model="businessForm.facebook" type="text" placeholder="usuario o URL">
            </div>
            <div class="input-box">
              <label>Página Web</label>
              <input v-model="businessForm.website" type="text" placeholder="https://">
            </div>
          </div>

          <!-- GALERIA DE IMAGENES -->
          <div class="form-section-label mt-4">📸 Galería de Imágenes</div>
          <div class="form-group">
            <label>Fotos adicionales (menú, ambiente, experiencias)</label>
            <!-- Drop zone -->
            <div class="gallery-upload-zone">
              <input
                type="file"
                id="gallery-input"
                accept="image/*"
                multiple
                @change="handleGalleryFiles"
              >
              <label for="gallery-input" class="gallery-upload-label">
                <span class="material-icons notranslate" style="font-size:36px" translate="no">add_photo_alternate</span>
                <span>Agregar fotos a la galería</span>
                <span style="font-size:0.75rem; color: #fee715; margin-top: 4px;">
                  💡 <strong>Mejor visual:</strong> Usa formato horizontal / apaisado (16:9) como <strong>1200x675px</strong>.
                </span>
                <span style="font-size:0.7rem;opacity:0.6; margin-top: 4px;">PNG, JPG hasta 5 MB cada una</span>
              </label>
            </div>

            <!-- Thumbnails row -->
            <div v-if="galleryPreviews.length > 0" class="gallery-thumbs">
              <div
                v-for="(src, idx) in galleryPreviews"
                :key="idx"
                class="gallery-thumb"
              >
                <img :src="src" alt="Foto galeria" />
                <button class="thumb-remove" @click="removeGalleryItem(idx)" type="button">
                  <span class="material-icons notranslate" translate="no">close</span>
                </button>
              </div>
            </div>
            <p v-else class="gallery-empty-hint">Sin fotos aún. Agrega imágenes para el carrusel del perfil.</p>
          </div>

          <button class="deploy-btn" :disabled="isLoading" @click="saveBusiness">
            <span class="material-icons notranslate" translate="no">{{ isLoading ? 'sync' : 'save' }}</span>
            {{ isLoading ? 'GUARDANDO...' : (businessForm.record_type === 'business' ? 'GUARDAR NEGOCIO' : 'GUARDAR ACTIVIDAD') }}
          </button>
          
          <p v-if="showMessage.text" :class="['message', showMessage.type]">{{ showMessage.text }}</p>
        </div>
      </section>

      <!-- PREVIEW PANEL -->
      <section class="preview-panel">
        <div class="section-title white">
          <span class="material-icons notranslate" translate="no">visibility</span>
          <h2>Visualización en App</h2>
        </div>

        <div class="preview-container">
          <!-- MOBILE PHONE MOCKUP -->
          <div class="phone-mockup">
            <div class="phone-content biz-page-preview custom-scrollbar">

              <!-- ── ACTIVITY PREVIEW ── -->
              <template v-if="businessForm.record_type === 'activity'">
                <section class="hero">
                  <video v-if="previewVideoUrl" :src="previewVideoUrl" class="hero-img" autoplay loop muted playsinline></video>
                  <img v-else :src="previewImageUrl" class="hero-img" alt="Hero" />
                  <div class="hero-gradient"></div>
                  <div class="hero-body">
                    <span class="hero-cat">{{ catEmoji }} {{ businessForm.category }}</span>
                    <h1 class="hero-name">{{ businessForm.name || 'Nombre de la Actividad' }}</h1>
                  </div>
                  <div class="hero-rule"></div>
                </section>

                <div class="pills-row-preview">
                  <div class="pill" v-if="businessForm.area"><span class="material-icons notranslate" translate="no">location_on</span> {{ businessForm.area }}</div>
                  <div class="pill" v-if="businessForm.activity_type === 'weekly' && businessForm.recurrence_day != null">
                    <span class="material-icons notranslate" translate="no">event_repeat</span>
                    Todos los {{ ['Dom','Lun','Mar','Mié','Jue','Vie','Sáb'][businessForm.recurrence_day] }}
                  </div>
                  <div class="pill" v-else-if="businessForm.start_date">
                    <span class="material-icons notranslate" translate="no">event</span>
                    {{ businessForm.start_date?.slice(5).replace('-','/') }}{{ businessForm.end_date ? ' – ' + businessForm.end_date.slice(5).replace('-','/') : '' }}
                  </div>
                  <div class="pill" v-if="businessForm.start_time">
                    <span class="material-icons notranslate" translate="no">schedule</span>
                    {{ businessForm.start_time }}{{ businessForm.end_time ? ' – ' + businessForm.end_time : '' }}
                  </div>
                </div>

                <section class="biz-section">
                  <div class="section-header">
                    <span class="section-accent"></span>
                    <h2 class="section-title">Acerca de la Actividad</h2>
                  </div>
                  <p class="biz-desc">{{ businessForm.description || 'Aquí aparecerá la descripción de la actividad.' }}</p>
                </section>

                <section v-if="galleryPreviews.length > 0" class="biz-section">
                  <div class="section-header">
                    <span class="section-accent"></span>
                    <h2 class="section-title">📸 Galería</h2>
                  </div>
                  <div class="gallery-mini-carousel">
                    <img v-for="(src, i) in galleryPreviews" :key="i" :src="src" class="gallery-mini-img" alt="Foto" />
                  </div>
                </section>

                <section v-if="businessForm.supplier_name || businessForm.whatsapp || businessForm.instagram" class="biz-section">
                  <div class="section-header">
                    <span class="section-accent"></span>
                    <h2 class="section-title">{{ businessForm.supplier_name || 'Proveedor / Operador' }}</h2>
                  </div>
                  <p class="biz-desc mb-4" v-if="businessForm.supplier_description">{{ businessForm.supplier_description }}</p>
                  <div class="social-links mt-4">
                    <button class="social-btn social-wa" v-if="businessForm.whatsapp"><span class="material-icons notranslate" translate="no">chat</span> WhatsApp</button>
                    <button class="social-btn social-ig" v-if="businessForm.instagram"><span class="material-icons notranslate" translate="no">photo_camera</span> Instagram</button>
                  </div>
                </section>
              </template>

              <!-- ── BUSINESS PREVIEW ── -->
              <template v-else>
                <section class="hero">
                  <video v-if="previewVideoUrl" :src="previewVideoUrl" class="hero-img" autoplay loop muted playsinline></video>
                  <img v-else :src="previewImageUrl" class="hero-img" alt="Hero" />
                  <div class="hero-gradient"></div>
                  <div class="hero-body">
                    <span class="hero-cat">{{ catEmoji }} {{ businessForm.category }}</span>
                    <h1 class="hero-name">{{ businessForm.name || 'Nombre del Negocio' }}</h1>
                  </div>
                  <div class="hero-rule"></div>
                </section>

                <div class="pills-row-preview">
                  <div class="pill" v-if="businessForm.area"><span class="material-icons notranslate" translate="no">location_on</span> {{ businessForm.area }}</div>
                  <div class="pill" v-if="businessForm.schedule"><span class="material-icons notranslate" translate="no">schedule</span> {{ businessForm.schedule }}</div>
                  <div class="pill" v-if="businessForm.phone"><span class="material-icons notranslate" translate="no">phone</span> {{ businessForm.phone }}</div>
                </div>

                <section class="biz-section">
                  <div class="section-header">
                    <span class="section-accent"></span>
                    <h2 class="section-title">Acerca del Negocio</h2>
                  </div>
                  <p class="biz-desc">{{ businessForm.description || 'Aquí aparecerá la descripción del negocio.' }}</p>
                </section>

                <section v-if="galleryPreviews.length > 0" class="biz-section">
                  <div class="section-header">
                    <span class="section-accent"></span>
                    <h2 class="section-title">📸 Galería</h2>
                  </div>
                  <div class="gallery-mini-carousel">
                    <img v-for="(src, i) in galleryPreviews" :key="i" :src="src" class="gallery-mini-img" alt="Foto" />
                  </div>
                </section>

                <section class="biz-section">
                  <div class="section-header">
                    <span class="section-accent"></span>
                    <h2 class="section-title">Contacto</h2>
                  </div>
                  <div class="social-links mt-4">
                    <button class="social-btn social-wa" v-if="businessForm.whatsapp"><span class="material-icons notranslate" translate="no">chat</span> WhatsApp</button>
                    <button class="social-btn social-ig" v-if="businessForm.instagram"><span class="material-icons notranslate" translate="no">photo_camera</span> Instagram</button>
                    <button class="social-btn" v-if="businessForm.facebook" style="background:rgba(59,130,246,0.15);color:#60a5fa"><span class="material-icons notranslate" translate="no">public</span> Facebook</button>
                  </div>
                </section>

                <div class="cta-bar">
                  <button class="cta-map"><span class="material-icons notranslate" translate="no">near_me</span> Ver en el Mapa</button>
                </div>
              </template>

            </div>
          </div>
          <p class="preview-hint mt-3 text-center text-sm text-gray-400">Interactúa con el scroll para ver cómo luce el perfil</p>
        </div>
      </section>
    </div>
  </div>
</template>

<style scoped>
.admin-editor-view {
  min-height: 100vh;
  background: #0f172a;
  color: white;
  padding: 40px;
  font-family: 'Inter', sans-serif;
}

.nexus-admin-header {
  display: flex;
  align-items: center;
  gap: 24px;
  margin-bottom: 40px;
}

.back-btn {
  background: rgba(255,255,255,0.1);
  border: none;
  color: white;
  width: 44px;
  height: 44px;
  border-radius: 12px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
}

.nexus-admin-header h1 {
  font-size: 2rem;
  font-weight: 800;
  margin: 0;
  background: linear-gradient(135deg, #fff 0%, #94a3b8 100%);
  background-clip: text;
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}

.admin-grid-layout {
  display: grid;
  grid-template-columns: 1fr 400px;
  gap: 40px;
}

.nexus-glass {
  background: rgba(30, 41, 59, 0.5);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 32px;
  padding: 32px;
}

.section-title {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 32px;
  color: #94a3b8;
}

.section-title h2 {
  font-size: 1.25rem;
  margin: 0;
}

.section-title.white {
  color: white;
}

.nexus-form {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.grid-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.form-group label {
  font-size: 0.85rem;
  font-weight: 600;
  color: #94a3b8;
}

.form-group input, .nexus-select, .nexus-textarea {
  background: rgba(15, 23, 42, 0.5);
  border: 1px solid rgba(255, 255, 255, 0.1);
  padding: 14px 16px;
  border-radius: 12px;
  color: white;
  font-size: 1rem;
  outline: none;
  transition: all 0.3s;
}

.nexus-select {
  cursor: pointer;
  appearance: none;
}

.nexus-textarea {
  resize: vertical;
  min-height: 100px;
}

.form-group input:focus, .nexus-select:focus, .nexus-textarea:focus {
  border-color: #fee715;
  box-shadow: 0 0 0 4px rgba(254, 231, 21, 0.1);
}

.file-upload-wrapper {
  position: relative;
  width: 100%;
}

.file-upload-wrapper input[type="file"] {
  position: absolute;
  width: 0.1px;
  height: 0.1px;
  opacity: 0;
  overflow: hidden;
  z-index: -1;
}

.file-label {
  display: flex !important;
  align-items: center;
  justify-content: center;
  gap: 10px;
  background: rgba(254, 231, 21, 0.1) !important;
  border: 1px dashed #fee715 !important;
  padding: 12px !important;
  border-radius: 12px;
  color: #fee715 !important;
  font-weight: 800;
  cursor: pointer;
  transition: all 0.3s;
  font-size: 0.8rem;
}

.whatsapp-input {
  display: flex;
  background: rgba(15, 23, 42, 0.5);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  overflow: hidden;
}

.whatsapp-input .prefix {
  padding: 14px 16px;
  background: rgba(255,255,255,0.05);
  color: #94a3b8;
  font-weight: 700;
}

.whatsapp-input input {
  flex: 1;
  border: none;
  background: transparent;
}

.deploy-btn {
  margin-top: 20px;
  background: #fee715;
  color: #101820;
  border: none;
  padding: 20px;
  border-radius: 16px;
  font-weight: 800;
  font-size: 1.1rem;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
  transition: all 0.3s;
}

.deploy-btn:hover:not(:disabled) {
  transform: translateY(-4px);
}

.deploy-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.message {
  text-align: center;
  font-weight: bold;
  margin-top: 10px;
}
.message.success { color: #25d366; }
.message.error { color: #ef4444; }

/* ── PHONE MOCKUP FOR PREVIEW ── */
.phone-mockup {
  width: 375px;
  height: 750px;
  background: #101820;
  border: 12px solid #1e293b;
  border-radius: 40px;
  overflow: hidden;
  box-shadow: 0 30px 60px rgba(0,0,0,0.5);
  position: relative;
  margin: 0 auto;
}

.phone-content {
  width: 100%;
  height: 100%;
  overflow-y: auto;
  position: relative;
}

/* ── PREVIEW BIZ PAGE STYLES ── */
.biz-page-preview {
  background: #101820;
  color: white;
  font-family: sans-serif;
}

.hero {
  position: relative;
  height: 280px;
}
.hero-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}
.hero-gradient {
  position: absolute;
  inset: 0;
  background: linear-gradient(transparent 30%, rgba(0,0,0,0.9) 100%);
}
.hero-body {
  position: absolute;
  bottom: 0;
  width: 100%;
  text-align: center;
  padding: 20px;
}
.hero-cat {
  background: #fee715;
  color: black;
  font-size: 0.7rem;
  font-weight: 800;
  padding: 4px 10px;
  border-radius: 20px;
  display: inline-block;
  margin-bottom: 8px;
}
.hero-name {
  font-size: 1.6rem;
  font-weight: 900;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0,0,0,0.5);
}
.hero-rule {
  position: absolute;
  bottom: 0;
  width: 100%;
  height: 3px;
  background: linear-gradient(90deg, transparent, #fee715 40%, transparent);
}

.pills-row-preview {
  display: flex;
  gap: 8px;
  padding: 16px;
  overflow-x: auto;
  scrollbar-width: none;
}
.pill {
  background: rgba(255,255,255,0.05);
  border: 1px solid rgba(255,255,255,0.1);
  padding: 6px 12px;
  border-radius: 20px;
  font-size: 0.75rem;
  display: flex;
  align-items: center;
  gap: 6px;
  white-space: nowrap;
}
.pill .material-icons { font-size: 14px; color: #fee715; }

.biz-section { padding: 20px 16px; border-bottom: 1px solid rgba(255,255,255,0.05); }
.section-header { display: flex; align-items: center; gap: 8px; margin-bottom: 12px; }
.section-accent { width: 4px; height: 18px; background: #fee715; border-radius: 4px; }
.section-title { font-size: 1rem; font-weight: 800; margin: 0; }
.biz-desc { font-size: 0.85rem; color: #a1a1aa; line-height: 1.5; }

.social-links { display: flex; gap: 8px; flex-wrap: wrap; }
.social-btn {
  flex: 1;
  padding: 10px;
  border-radius: 12px;
  border: none;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
}
.social-wa { background: #128c7e; color: white; }
.social-ig { background: linear-gradient(45deg, #f09433 0%, #e6683c 25%, #dc2743 50%, #cc2366 75%, #bc1888 100%); color: white; }

.cta-bar {
  position: sticky;
  bottom: 0px;
  width: 100%;
  padding: 16px;
  background: rgba(16, 24, 32, 0.95);
  backdrop-filter: blur(10px);
  border-top: 1px solid rgba(255,255,255,0.1);
}
.cta-map {
  width: 100%;
  padding: 14px;
  border-radius: 100px;
  background: white;
  color: black;
  font-weight: 800;
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}

/* ── GALLERY UPLOAD ── */
.gallery-upload-zone {
  position: relative;
}
.gallery-upload-zone input[type="file"] {
  position: absolute;
  width: 0.1px;
  height: 0.1px;
  opacity: 0;
  z-index: -1;
}
.gallery-upload-label {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 28px;
  border: 2px dashed rgba(254, 231, 21, 0.4);
  border-radius: 16px;
  background: rgba(254, 231, 21, 0.05);
  color: #fee715;
  cursor: pointer;
  font-weight: 700;
  transition: all 0.25s;
  text-align: center;
}
.gallery-upload-label:hover {
  border-color: #fee715;
  background: rgba(254, 231, 21, 0.1);
}

.gallery-thumbs {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-top: 14px;
}

.gallery-thumb {
  position: relative;
  width: 90px;
  height: 90px;
  border-radius: 12px;
  overflow: hidden;
  border: 2px solid rgba(255,255,255,0.1);
  flex-shrink: 0;
}

.gallery-thumb img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.thumb-remove {
  position: absolute;
  top: 4px;
  right: 4px;
  background: rgba(239,68,68,0.9);
  border: none;
  border-radius: 50%;
  width: 22px;
  height: 22px;
  color: white;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0;
  backdrop-filter: blur(4px);
}
.thumb-remove .material-icons { font-size: 14px; }

.gallery-empty-hint {
  margin-top: 10px;
  font-size: 0.78rem;
  color: #64748b;
  font-style: italic;
}

/* ── GALLERY PREVIEW CAROUSEL (mini) ── */
.gallery-mini-carousel {
  display: flex;
  gap: 8px;
  overflow-x: auto;
  scrollbar-width: none;
  padding-bottom: 4px;
}
.gallery-mini-carousel::-webkit-scrollbar { display: none; }
.gallery-mini-img {
  width: 110px;
  height: 80px;
  border-radius: 10px;
  object-fit: cover;
  flex-shrink: 0;
  border: 1px solid rgba(255,255,255,0.1);
}
</style>
