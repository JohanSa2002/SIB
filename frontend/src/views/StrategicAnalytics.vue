<template>
  <div class="strategic-analytics">
    <div class="header-section">
      <div class="top-row">
        <button class="download-btn" @click="generateReport">
          <span class="material-icons notranslate" translate="no">description</span>
          Descargar Informe
        </button>
        <div class="badge">INTELIGENCIA ESTRATÉGICA</div>
      </div>
      <h1>Centro de Operaciones</h1>
      <p class="subtitle">Análisis segmentado de rendimiento SIB</p>
    </div>

    <!-- TACTICAL TAB SELECTOR -->
    <div class="tabs-control">
      <button 
        class="tab-btn" 
        :class="{ active: activeTab === 'overview' }"
        @click="activeTab = 'overview'"
      >
        <span class="material-icons notranslate" translate="no">dashboard</span>
        Visión General
      </button>
      <button 
        class="tab-btn" 
        :class="{ active: activeTab === 'transport' }"
        @click="activeTab = 'transport'"
      >
        <span class="material-icons notranslate" translate="no">directions_bus</span>
        Logística de Transporte
      </button>
      <button 
        class="tab-btn" 
        :class="{ active: activeTab === 'commerce' }"
        @click="activeTab = 'commerce'"
      >
        <span class="material-icons notranslate" translate="no">storefront</span>
        Inteligencia Comercial
      </button>
      <button 
        class="tab-btn" 
        :class="{ active: activeTab === 'tourist_transport' }"
        @click="activeTab = 'tourist_transport'"
      >
        <span class="material-icons notranslate" translate="no">directions_car</span>
        Transporte Turístico y Taxis
      </button>
    </div>

    <div v-if="loading" class="loading-state">
      <span class="material-icons spin notranslate" translate="no">sync</span>
      <p>Sincronizando con la red...</p>
    </div>

    <template v-else>
      <!-- SECTION 1: OVERVIEW -->
      <div v-if="activeTab === 'overview'" class="tab-content animate-fade">
        <div class="dashboard-layout">
          <div class="main-content">
            <div class="kpi-grid">
              <div class="kpi-card user-active">
                <div class="kpi-icon"><span class="material-icons notranslate" translate="no">person</span></div>
                <div class="kpi-data">
                  <span class="kpi-value">{{ stats.users?.registered_active || 0 }}</span>
                  <span class="kpi-label">Usuarios Registrados Activos</span>
                </div>
              </div>
              <div class="kpi-card">
                <div class="kpi-icon"><span class="material-icons notranslate" translate="no">analytics</span></div>
                <div class="kpi-data">
                  <span class="kpi-value">{{ totalInteractionCount }}</span>
                  <span class="kpi-label">Interacciones Totales Hoy</span>
                </div>
              </div>
            </div>

            <section class="analysis-section mini">
              <div class="section-header">
                <span class="material-icons notranslate" translate="no">schedule</span>
                <h2>Mapa de Calor Horario</h2>
              </div>
              <div class="chart-container large">
                <Line :data="usageChartData" :options="usageChartOptions" />
              </div>
            </section>
          </div>
          <aside class="side-info">
            <div class="info-box">
              <span class="material-icons notranslate" translate="no">groups</span>
              <h4>Control de Tráfico</h4>
              <p>Esta sección muestra la salud general de la app. Si la línea de invitados supera por mucho a la de registrados, es momento de lanzar una campaña de fidelización.</p>
            </div>
          </aside>
        </div>
      </div>

      <!-- SECTION 2: TRANSPORT -->
      <div v-if="activeTab === 'transport'" class="tab-content animate-fade">
        <div class="dashboard-layout">
          <div class="main-content">
            <!-- RUTAS -->
            <section class="analysis-section">
              <div class="section-header">
                <span class="material-icons notranslate" translate="no">bar_chart</span>
                <h2>Rutas Turísticas más Consultadas</h2>
              </div>
              <div class="chart-container">
                <Bar :data="routesChartData" :options="routesChartOptions" />
              </div>
            </section>

            <!-- CASETAS -->
            <section class="analysis-section">
              <div class="section-header">
                <span class="material-icons notranslate" translate="no">location_on</span>
                <h2>Puntos de Interés: Casetas (Paradas)</h2>
              </div>
              <div class="data-table-wrapper">
                <table class="data-table">
                  <thead>
                    <tr>
                      <th>Ruta consultada</th>
                      <th>Peticiones</th>
                      <th>Popularidad</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr v-for="stop in stats.top_stops" :key="stop.id">
                      <td class="id-cell">{{ stop.id }}</td>
                      <td>{{ stop.count }}</td>
                      <td>
                        <div class="progress-bar">
                          <div class="progress-fill" :style="{ width: (stop.count / maxStopCount * 100) + '%' }"></div>
                        </div>
                      </td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </section>

            <!-- RENDIMIENTO SHUTTLES REMOVIDO DE AQUÍ -->
          </div>
          <aside class="side-info">
            <div class="info-box accent">
              <span class="material-icons notranslate" translate="no">local_shipping</span>
              <h4>Optimización de Logística</h4>
              <p>Identifique paradas saturadas para coordinar con los conductores de transporte público local.</p>
            </div>
          </aside>
        </div>
      </div>

      <!-- SECTION: TOURIST TRANSPORT & TAXIS -->
      <div v-if="activeTab === 'tourist_transport'" class="tab-content animate-fade">
        <div class="dashboard-layout">
          <div class="main-content">
            <!-- RENDIMIENTO SHUTTLES -->
            <section class="analysis-section">
              <div class="section-header">
                <span class="material-icons notranslate" translate="no">airport_shuttle</span>
                <h2>Interacciones y Rendimiento (Shuttles Turísticos)</h2>
              </div>
              <div class="data-table-wrapper">
                <table class="data-table">
                  <thead>
                    <tr>
                      <th>Shuttle</th>
                      <th>Interés (Vistas)</th>
                      <th>Reservas & Llamadas</th>
                      <th>Ratio de Conversión</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr v-for="(data, name) in stats.shuttles" :key="name">
                      <td class="id-cell">{{ name }}</td>
                      <td>{{ data.views }}</td>
                      <td>
                        <div style="display:flex; gap: 12px; align-items:center;">
                          <span title="WhatsApp" style="display:flex; align-items:center; gap:2px;"><span class="material-icons notranslate" style="font-size:14px; color:#25D366;" translate="no">chat</span> {{ data.whatsapp }}</span>
                          <span title="Llamadas" style="display:flex; align-items:center; gap:2px;"><span class="material-icons notranslate" style="font-size:14px; color:#cbd5e1;" translate="no">phone</span> {{ data.calls }}</span>
                        </div>
                      </td>
                      <td>
                        <div style="display:flex; flex-direction:column; gap:4px;">
                          <div class="mini-bar"><div class="fill" :style="{ width: calculateConversion(data.views, data.contacts) + '%' }"></div></div>
                          <span style="font-size: 0.65rem; color: #64748b; font-weight:700;">{{ calculateConversion(data.views, data.contacts) }}%</span>
                        </div>
                      </td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </section>

            <!-- RENDIMIENTO TAXIS -->
            <section class="analysis-section">
              <div class="section-header">
                <span class="material-icons notranslate" translate="no">local_taxi</span>
                <h2>Contactos y Demanda de Taxis Locales</h2>
              </div>
              <div class="data-table-wrapper">
                <table class="data-table">
                  <thead>
                    <tr>
                      <th>Taxista</th>
                      <th>Llamadas (Demanda Directa)</th>
                      <th>Favoritos (Fidelización)</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr v-for="(data, name) in stats.taxis" :key="name">
                      <td class="id-cell">{{ name }}</td>
                      <td>
                        <div style="display:flex; align-items:center; gap:4px;">
                          <span class="material-icons notranslate" style="color:#cbd5e1; font-size:16px" translate="no">phone</span>
                          {{ data.calls }}
                        </div>
                      </td>
                      <td>
                        <div style="display:flex; align-items:center; gap:4px;">
                          <span class="material-icons notranslate" style="color:#e91e63; font-size:16px" translate="no">favorite</span>
                          {{ data.favs }}
                        </div>
                      </td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </section>
          </div>
          
          <aside class="side-info">
            <div class="info-box accent">
              <span class="material-icons notranslate" translate="no">directions_car</span>
              <h4>Análisis de Turismo y Taxis</h4>
              <p>Mide el interés de viaje en la región. Las rutas con conversión mayor al 15% indican una demanda fuerte de movilidad pagada. Monitorea los taxistas con más favoritos para destacar su exclusividad o certificar su servicio.</p>
            </div>
          </aside>
        </div>
      </div>

      <!-- SECTION 3: COMMERCE -->
      <div v-if="activeTab === 'commerce'" class="tab-content animate-fade">
        <div class="dashboard-layout">
          <div class="main-content">
            <div class="kpi-grid">
              <div class="kpi-card">
                <div class="kpi-icon biz"><span class="material-icons notranslate" translate="no">storefront</span></div>
                <div class="kpi-data">
                  <span class="kpi-value">{{ stats.summary?.total_biz_views || 0 }}</span>
                  <span class="kpi-label">Visitas a Negocios</span>
                </div>
              </div>
            </div>

            <section class="analysis-section">
              <div class="section-header" style="justify-content: space-between; flex-wrap: wrap; gap: 16px;">
                <div style="display:flex; align-items:center; gap: 12px;">
                  <span class="material-icons notranslate" translate="no">ads_click</span>
                  <h2>Impacto de Aliados Comerciales</h2>
                </div>
                <div class="search-box">
                  <span class="material-icons notranslate" translate="no">search</span>
                  <input v-model="commerceSearchQuery" type="text" placeholder="Buscar negocio o actividad..." />
                  <button v-if="commerceSearchQuery" @click="commerceSearchQuery = ''" class="clear-btn">
                    <span class="material-icons notranslate" translate="no">close</span>
                  </button>
                </div>
              </div>
              <div class="business-list">
                <div v-for="group in groupedBusinesses" :key="group.name" class="biz-group">

                  <!-- ── PARENT BUSINESS CARD ── -->
                  <div class="business-card-analytics" :class="{ 'biz-type-parent': group.isParent, 'biz-type-standalone': !group.isParent }">
                    <div class="business-header">
                      <div class="business-title-info">
                        <div class="biz-icon-box">
                          <span class="material-icons notranslate" translate="no">{{ group.isParent ? 'storefront' : 'flag' }}</span>
                        </div>
                        <div>
                          <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                            <h3>{{ group.name }}</h3>
                            <span v-if="group.isExpired" class="expired-badge">Expirada</span>
                          </div>
                          <span class="biz-type-label">{{ group.isParent ? 'Negocio' : 'Actividad independiente' }}</span>
                        </div>
                      </div>
                      <div class="business-total-badge">
                        <span class="material-icons notranslate" translate="no">data_exploration</span>
                        <span><b>{{ (group.data.views||0) + (group.data.social||0) + (group.data.calls||0) + (group.data.location||0) + (group.data.favs||0) }}</b> Interacciones</span>
                      </div>
                    </div>

                    <div class="business-details-grid">
                      <div class="detail-item">
                        <span class="material-icons notranslate" style="color:#cbd5e1" translate="no">visibility</span>
                        <div class="detail-info"><span class="detail-value">{{ group.data.views }}</span><span class="detail-label">Vistas</span></div>
                      </div>
                      <div class="detail-item">
                        <span class="material-icons notranslate" style="color:#25D366" translate="no">chat</span>
                        <div class="detail-info"><span class="detail-value">{{ group.data.social }}</span><span class="detail-label">Redes / WP</span></div>
                      </div>
                      <div class="detail-item">
                        <span class="material-icons notranslate" style="color:#f87171" translate="no">phone</span>
                        <div class="detail-info"><span class="detail-value">{{ group.data.calls }}</span><span class="detail-label">Llamadas</span></div>
                      </div>
                      <div class="detail-item">
                        <span class="material-icons notranslate" style="color:#60a5fa" translate="no">place</span>
                        <div class="detail-info"><span class="detail-value">{{ group.data.location }}</span><span class="detail-label">Mapas</span></div>
                      </div>
                      <div class="detail-item">
                        <span class="material-icons notranslate" style="color:#e91e63" translate="no">favorite</span>
                        <div class="detail-info"><span class="detail-value">{{ group.data.favs }}</span><span class="detail-label">Favoritos</span></div>
                      </div>
                    </div>


                  </div>

                  <!-- ── ACTIVITIES NESTED BELOW PARENT ── -->
                  <div v-if="group.activities.length > 0" class="activities-nest">
                    <div class="activities-nest-label">
                      <span class="material-icons notranslate" translate="no">subdirectory_arrow_right</span>
                      Actividades de {{ group.name }}
                    </div>
                    <div v-for="act in group.activities" :key="act.name" class="activity-analytics-row">
                      <div class="act-row-title">
                        <span class="act-dot"></span>
                        <span class="act-name">{{ act.name }}</span>
                        <span v-if="act.isExpired" class="expired-badge mini">Expirada</span>
                        <span class="act-total-badge">{{ (act.data.views||0) + (act.data.social||0) + (act.data.calls||0) + (act.data.favs||0) }} interacciones</span>
                      </div>
                      <div class="act-row-stats">
                        <span class="act-stat" title="Vistas"><span class="material-icons notranslate" translate="no">visibility</span>{{ act.data.views }}</span>
                        <span class="act-stat" title="Redes/WP"><span class="material-icons notranslate" translate="no">chat</span>{{ act.data.social }}</span>
                        <span class="act-stat" title="Llamadas"><span class="material-icons notranslate" translate="no">phone</span>{{ act.data.calls }}</span>
                        <span class="act-stat" title="Favoritos"><span class="material-icons notranslate" translate="no">favorite</span>{{ act.data.favs }}</span>
                      </div>
                    </div>
                  </div>

                </div>
              </div>
            </section>
          </div>
          <aside class="side-info">
            <div class="info-box">
              <span class="material-icons notranslate" translate="no">shopping_bag</span>
              <h4>Retorno Comercial</h4>
              <p>Analice qué negocios están monetizando mejor el tráfico de SIB. Use estos datos para ofrecer espacios publicitarios premium a los negocios con salud 'Baja'.</p>
            </div>
          </aside>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue';
import { supabase } from '@/supabase';
import { Bar, Line } from 'vue-chartjs';
import { Chart as ChartJS, Title, Tooltip, Legend, BarElement, CategoryScale, LinearScale, PointElement, LineElement } from 'chart.js';

ChartJS.register(Title, Tooltip, Legend, BarElement, CategoryScale, LinearScale, PointElement, LineElement);

const loading = ref(true);
const activeTab = ref('overview');
const commerceSearchQuery = ref('');
const stats = ref<any>({
  shuttles: {},
  businesses: {},
  routes: {},
  top_stops: [],
  bizMeta: {},  // id→{ record_type, parent_business_id, name } map
  users: { registered_active: 0, patterns: { registered: {}, guests: {} } },
  summary: { total_shuttle_contacts: 0, total_biz_views: 0 }
});

// Groups businesses and their activities for the Commerce tab
const groupedBusinesses = computed(() => {
  const meta: Record<string, any> = stats.value.bizMeta || {}
  const bizData: Record<string, any> = stats.value.businesses || {}

  // Index meta by name for fast lookups
  const metaByName: Record<string, any> = {}
  for (const m of Object.values(meta)) {
    if (m.name) metaByName[m.name] = m
  }

  // Identify parent businesses and orphan activities
  const parentNames = new Set(
    Object.values(meta)
      .filter((m: any) => m.record_type === 'business')
      .map((m: any) => m.name)
  )

  // Build id→name lookup
  const idToName: Record<string, string> = {}
  for (const m of Object.values(meta)) {
    if (m.id && m.name) idToName[m.id] = m.name
  }

  const groups: Array<{ name: string; data: any; isParent: boolean; isExpired?: boolean; activities: Array<{ name: string; data: any; isExpired?: boolean }> }> = []

  const todayStr = new Date().toLocaleDateString('sv-SE') // local YYYY-MM-DD

  for (const [name, data] of Object.entries(bizData)) {
    const m = metaByName[name]
    const isParent = !m || m.record_type === 'business'
    const isExpired = m?.end_date ? m.end_date < todayStr : false
    
    if (isParent) {
      // Find activities that belong to this parent
      const parentId = m?.id
      const activities: Array<{ name: string; data: any; isExpired: boolean }> = []
      for (const [actName, actData] of Object.entries(bizData)) {
        const actMeta = metaByName[actName]
        if (actMeta?.record_type === 'activity' && actMeta?.parent_business_id === parentId) {
          activities.push({ 
            name: actName, 
            data: actData,
            isExpired: actMeta?.end_date ? actMeta.end_date < todayStr : false
          })
        }
      }
      groups.push({ name, data, isParent: true, activities, isExpired })
    } else if (!m?.parent_business_id) {
      // Activity without parent — show as standalone
      groups.push({ name, data, isParent: false, activities: [], isExpired })
    }
    // Activities with a parent are rendered inside their parent — skip here
  }

  // Filter by search query
  const query = commerceSearchQuery.value.trim().toLowerCase()
  let filteredGroups = groups
  if (query) {
    filteredGroups = groups.filter(g => {
      const matchParent = g.name.toLowerCase().includes(query)
      const matchActs = g.activities.some(a => a.name.toLowerCase().includes(query))
      return matchParent || matchActs
    })
  }

  // Sort by total interactions descending
  return filteredGroups.sort((a, b) => {
    const totalA = (a.data.views || 0) + (a.data.social || 0) + (a.data.calls || 0)
    const totalB = (b.data.views || 0) + (b.data.social || 0) + (b.data.calls || 0)
    return totalB - totalA
  })
});

const totalInteractionCount = computed(() => {
  const s = stats.value.summary;
  return (s.total_shuttle_contacts || 0) + (s.total_biz_views || 0);
});

const maxStopCount = computed(() => {
  if (!stats.value.top_stops.length) return 1;
  return Math.max(...stats.value.top_stops.map((s: any) => s.count));
});

const generateReport = async () => {
  // OPTIMIZACIÓN: Carga dinámica de librerías pesadas para no afectar el rendimiento inicial
  const [{ jsPDF }, html2canvas] = await Promise.all([
    import('jspdf'),
    import('html2canvas').then(m => m.default)
  ]);

  const date = new Date().toLocaleDateString('es-ES', { month: 'long', year: 'numeric' });
  const doc = new jsPDF('p', 'mm', 'a4');
  const pageWidth = doc.internal.pageSize.getWidth();
  
  // 1. ENCABEZADO SIMPLISTA Y MONOCROMÁTICO
  doc.setTextColor(0, 0, 0); 
  doc.setFontSize(22);
  doc.setFont('helvetica', 'bold');
  doc.text('SIB COMMAND CENTER', 15, 20);
  
  doc.setTextColor(80, 80, 80);
  doc.setFontSize(10);
  doc.setFont('helvetica', 'normal');
  doc.text(`INFORME DE INTELIGENCIA ESTRATÉGICA - ${date.toUpperCase()}`, 15, 28);
  doc.text(`Generado el: ${new Date().toLocaleString()}`, pageWidth - 15, 28, { align: 'right' });

  // Línea separadora
  doc.setDrawColor(0, 0, 0);
  doc.setLineWidth(0.5);
  doc.line(15, 34, pageWidth - 15, 34);

  let cursorY = 48;

  // 2. RESUMEN EJECUTIVO
  doc.setTextColor(0, 0, 0);
  doc.setFontSize(14);
  doc.setFont('helvetica', 'bold');
  doc.text('1. RESUMEN DEL ECOSISTEMA', 15, cursorY);
  cursorY += 10;
  
  doc.setFontSize(11);
  doc.setFont('helvetica', 'normal');
  const summaryText = `Durante el periodo actual, se han detectado ${stats.value.users?.registered_active || 0} usuarios registrados activos. Las interacciones totales en la red ascienden a ${totalInteractionCount.value}, demostrando un flujo de actividad estable.`;
  const splitSummary = doc.splitTextToSize(summaryText, pageWidth - 30);
  doc.text(splitSummary, 15, cursorY);
  cursorY += splitSummary.length * 7;

  // 3. CAPTURA DE GRÁFICOS (Solo si están visibles o los forzamos)
  // Nota: html2canvas captura el DOM. Intentaremos capturar los contenedores de las gráficas
  const charts = document.querySelectorAll('.chart-container');
  if (charts.length > 0) {
    doc.setFontSize(14);
    doc.setFont('helvetica', 'bold');
    doc.text('2. ANÁLISIS VISUAL DE TENDENCIAS', 15, cursorY);
    cursorY += 10;

    for (const chart of Array.from(charts).slice(0, 2)) {
      if (cursorY > 220) { doc.addPage(); cursorY = 20; }
      // Capturamos con fondo blanco para que sea acorde al tema monocromático
      const canvas = await html2canvas(chart as HTMLElement, { backgroundColor: '#ffffff' });
      const imgData = canvas.toDataURL('image/png');
      doc.addImage(imgData, 'PNG', 15, cursorY, pageWidth - 30, 60);
      cursorY += 70;
    }
  }

  // 4. TABLAS DE DATOS (TRANSPORTE & CASETAS)
  if (cursorY > 220) { doc.addPage(); cursorY = 20; }
  doc.setTextColor(0, 0, 0);
  doc.setFontSize(14);
  doc.setFont('helvetica', 'bold');
  doc.text('3. LOGÍSTICA Y MOVILIDAD TÁCTICA', 15, cursorY);
  cursorY += 10;

  doc.setFontSize(11);
  doc.setFont('helvetica', 'normal');
  doc.text('Impacto de estaciones y rutas:', 15, cursorY);
  cursorY += 8;
  
  doc.setFontSize(10);
  doc.setTextColor(50, 50, 50);
  const allRoutes = Object.entries(stats.value.routes || {})
      .map(([id, data]: any) => ({ id, count: data.views }))
      .sort((a, b) => b.count - a.count);
      
  allRoutes.forEach((stop: any) => {
    if (cursorY > 270) { doc.addPage(); cursorY = 20; }
    doc.text(`- Ruta/Caseta ${stop.id}: ${stop.count} interacciones del mes`, 20, cursorY);
    cursorY += 6;
  });

  // 4. TRANSPORTE TURÍSTICO Y TAXIS
  cursorY += 10;
  if (cursorY > 230) { doc.addPage(); cursorY = 20; }
  doc.setTextColor(0, 0, 0);
  doc.setFontSize(14);
  doc.setFont('helvetica', 'bold');
  doc.text('4. TRANSPORTE TURÍSTICO Y TAXIS', 15, cursorY);
  cursorY += 10;
  
  if (Object.keys(stats.value.shuttles || {}).length > 0) {
    doc.setFontSize(11);
    doc.setFont('helvetica', 'normal');
    doc.text('Interacciones y Rendimiento (Shuttles Turísticos):', 15, cursorY);
    cursorY += 8;
    
    doc.setFontSize(10);
    doc.setTextColor(50, 50, 50);
    Object.entries(stats.value.shuttles || {}).forEach(([name, data]: any) => {
      if (cursorY > 270) { doc.addPage(); cursorY = 20; }
      doc.text(`- ${name}: Vistas: ${data.views} | WhatsApp: ${data.whatsapp} | Llamadas: ${data.calls} | Ratio de Conversión: ${calculateConversion(data.views, data.contacts)}%`, 20, cursorY);
      cursorY += 6;
    });
    cursorY += 4;
  }
  
  if (Object.keys(stats.value.taxis || {}).length > 0) {
    doc.setTextColor(0, 0, 0);
    doc.setFontSize(11);
    doc.setFont('helvetica', 'normal');
    doc.text('Contactos y Demanda de Taxis Locales:', 15, cursorY);
    cursorY += 8;
    
    doc.setFontSize(10);
    doc.setTextColor(50, 50, 50);
    Object.entries(stats.value.taxis || {}).forEach(([name, data]: any) => {
      if (cursorY > 270) { doc.addPage(); cursorY = 20; }
      doc.text(`- ${name}: Llamadas: ${data.calls} | Favoritos: ${data.favs}`, 20, cursorY);
      cursorY += 6;
    });
  }

  // 5. INTELIGENCIA COMERCIAL
  cursorY += 10;
  if (cursorY > 250) { doc.addPage(); cursorY = 20; }
  doc.setTextColor(0, 0, 0);
  doc.setFontSize(14);
  doc.setFont('helvetica', 'bold');
  doc.text('5. IMPACTO COMERCIAL (ALIADOS)', 15, cursorY);
  cursorY += 10;
  
  const standaloneActivities: any[] = [];
  
  groupedBusinesses.value.forEach((group: any) => {
    if (group.isParent) {
      if (cursorY > 260) { doc.addPage(); cursorY = 20; }
      doc.setFontSize(11);
      doc.setFont('helvetica', 'bold');
      doc.setTextColor(40, 40, 40);
      const total = (group.data.views || 0) + (group.data.social || 0) + (group.data.calls || 0);
      doc.text(`[Negocio] ${group.name} - ${total} Interacciones`, 15, cursorY);
      cursorY += 6;
      
      doc.setFontSize(9);
      doc.setFont('helvetica', 'normal');
      doc.setTextColor(100, 100, 100);
      doc.text(`Vistas: ${group.data.views||0} | Redes: ${group.data.social||0} | Llamadas: ${group.data.calls||0} | Mapas: ${group.data.location||0} | Favs: ${group.data.favs||0}`, 20, cursorY);
      cursorY += 8;

      if (group.activities && group.activities.length > 0) {
        group.activities.forEach((act: any) => {
          if (cursorY > 270) { doc.addPage(); cursorY = 20; }
          const actTotal = (act.data.views || 0) + (act.data.social || 0) + (act.data.calls || 0);
          doc.setFontSize(10);
          doc.setFont('helvetica', 'bold');
          doc.setTextColor(80, 80, 80);
          doc.text(`> [Actividad] ${act.name} ${act.isExpired ? '(Expirada)' : ''} - ${actTotal} interacciones`, 20, cursorY);
          cursorY += 5;
          doc.setFontSize(9);
          doc.setFont('helvetica', 'normal');
          doc.setTextColor(120, 120, 120);
          doc.text(`Vistas: ${act.data.views||0} | Redes: ${act.data.social||0} | Llamadas: ${act.data.calls||0} | Mapas: ${act.data.location||0} | Favs: ${act.data.favs||0}`, 26, cursorY);
          cursorY += 7;
        });
      }
      cursorY += 4;
    } else {
      standaloneActivities.push(group);
    }
  });

  if (standaloneActivities.length > 0) {
    if (cursorY > 250) { doc.addPage(); cursorY = 20; }
    doc.setFontSize(12);
    doc.setFont('helvetica', 'bold');
    doc.setTextColor(0, 0, 0);
    doc.text('ACTIVIDADES INDEPENDIENTES', 15, cursorY);
    cursorY += 10;

    standaloneActivities.forEach((act: any) => {
      if (cursorY > 270) { doc.addPage(); cursorY = 20; }
      const total = (act.data.views || 0) + (act.data.social || 0) + (act.data.calls || 0);
      doc.setFontSize(10);
      doc.setFont('helvetica', 'bold');
      doc.setTextColor(60, 60, 60);
      doc.text(`[Actividad] ${act.name} ${act.isExpired ? '(Expirada)' : ''} - ${total} interacciones`, 15, cursorY);
      cursorY += 5;
      doc.setFontSize(9);
      doc.setFont('helvetica', 'normal');
      doc.setTextColor(100, 100, 100);
      doc.text(`Vistas: ${act.data.views||0} | Redes: ${act.data.social||0} | Llamadas: ${act.data.calls||0} | Mapas: ${act.data.location||0} | Favs: ${act.data.favs||0}`, 20, cursorY);
      cursorY += 8;
    });
  }

  // FOOTER
  const totalPages = doc.internal.pages.length - 1;
  doc.setDrawColor(200, 200, 200);
  doc.setLineWidth(0.3);
  for (let i = 1; i <= totalPages; i++) {
    doc.setPage(i);
    doc.line(15, 282, pageWidth - 15, 282);
    doc.setFontSize(8);
    doc.setTextColor(120, 120, 120);
    doc.text(`SIB Command Center - Página ${i} de ${totalPages} - Confidencial Admin`, pageWidth / 2, 287, { align: 'center' });
  }

  doc.save(`Informe_Estrategico_SIB_${date.replace(/ /g, '_')}.pdf`);
};

// CHARTS CONFIGURATION (MISMOS DATOS QUE ANTES)
const usageChartData = computed(() => {
  const hours = Array.from({ length: 24 }, (_, i) => i);
  return {
    labels: hours.map(h => `${h}:00`),
    datasets: [
      { label: 'Registrados', data: hours.map(h => stats.value.users.patterns.registered[h] || 0), borderColor: '#fee715', backgroundColor: 'rgba(254, 231, 21, 0.2)', tension: 0.4, fill: true },
      { label: 'Invitados', data: hours.map(h => stats.value.users.patterns.guests[h] || 0), borderColor: '#64748b', backgroundColor: 'rgba(100, 116, 139, 0.1)', tension: 0.4, fill: true }
    ]
  };
});

const routesChartData = computed(() => {
  // FIX: read from stats.routes (schedule_viewed events) instead of shuttles
  const routes = stats.value.routes || {};
  const labels = Object.keys(routes).sort((a, b) => routes[b].views - routes[a].views);
  return {
    labels: labels.slice(0, 8),
    datasets: [{ label: 'Consultas', data: labels.slice(0, 8).map(l => routes[l].views), backgroundColor: '#fee715', borderRadius: 10 }]
  };
});

const usageChartOptions = { responsive: true, maintainAspectRatio: false, plugins: { legend: { labels: { color: '#cbd5e1' } } }, scales: { y: { grid: { color: 'rgba(255,255,255,0.05)' }, ticks: { color: '#64748b' } }, x: { ticks: { color: '#64748b' } } } };
const routesChartOptions = { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true, grid: { color: 'rgba(255,255,255,0.05)' }, ticks: { color: '#64748b' } }, x: { ticks: { color: '#64748b' } } } };

const calculateConversion = (views: number, actions: number) => (views > 0 ? ((actions / views) * 100).toFixed(1) : 0);
const getHealthClass = (rate: any) => (parseFloat(rate) > 20 ? 'excellent' : parseFloat(rate) > 10 ? 'good' : 'low');
const getHealthLabel = (rate: any) => (parseFloat(rate) > 20 ? 'Alta' : parseFloat(rate) > 10 ? 'Media' : 'Baja');

onMounted(async () => {
  try {
    const [
      { count: userCount },
      { data: events },
      { data: allBusinesses },
      { data: allShuttles }
    ] = await Promise.all([
      supabase.from('users').select('*', { count: 'exact', head: true }).eq('is_active', true),
      supabase.from('analytics_events').select('*').order('created_at', { ascending: false }).limit(5000),
      supabase.from('businesses').select('id, name, record_type, parent_business_id, end_date'),
      supabase.from('shuttles').select('company_name, vehicle_type')
    ])

    const shuttleStats: any = {}
    const taxiStats: any = {}
    const bizStats: any = {}
    const stopStats: any = {}
    const hourlyRegistered: any = {}
    const hourlyGuests: any = {}
    let total_shuttle_contacts = 0
    let total_biz_views = 0

    // Build bizMeta map for hierarchy grouping (id-indexed)
    const bizMeta: Record<string, any> = {}
    if (allBusinesses) {
      for (const b of allBusinesses) {
        if (b.name) {
          bizStats[b.name] = { views: 0, favs: 0, social: 0, location: 0, calls: 0 }
          bizMeta[b.id] = { id: b.id, name: b.name, record_type: b.record_type, parent_business_id: b.parent_business_id, end_date: b.end_date }
        }
      }
    }



    if (allShuttles) {
      for (const s of allShuttles) {
        const name = s.company_name || s.vehicle_type || 'shuttle'
        if (!shuttleStats[name]) {
          shuttleStats[name] = { views: 0, contacts: 0, calls: 0, whatsapp: 0 }
        }
      }
    }

    const safeRows = events || []
    
    for (const ev of safeRows) {
      const nameKey = ev.entity_name || ev.entity_id
      const hour = new Date(ev.created_at).getHours()
      if (ev.user_id) hourlyRegistered[hour] = (hourlyRegistered[hour] || 0) + 1
      else hourlyGuests[hour] = (hourlyGuests[hour] || 0) + 1

      if (ev.entity_type === 'shuttle') {
        if (!shuttleStats[nameKey]) {
          shuttleStats[nameKey] = { views: 0, contacts: 0, calls: 0, whatsapp: 0 }
        }
        
        if (ev.event_name === 'view_details') {
          shuttleStats[nameKey].views++
        } else if (ev.event_name === 'shuttle_contact') {
          shuttleStats[nameKey].contacts++
          total_shuttle_contacts++
          if (ev.properties?.action === 'whatsapp') shuttleStats[nameKey].whatsapp++
          if (ev.properties?.action === 'call') shuttleStats[nameKey].calls++
        }
        
      } else if (ev.entity_type === 'taxi') {
        if (!taxiStats[nameKey]) {
          taxiStats[nameKey] = { calls: 0, favs: 0 }
        }
        if (ev.event_name === 'taxi_click' && ev.properties?.action === 'call') {
          taxiStats[nameKey].calls++
        } else if (ev.event_name === 'favorite_add') {
          taxiStats[nameKey].favs++
        }
      } else if (ev.entity_type === 'business') {
        const meta = bizMeta[ev.entity_id]
        const isActivity = meta?.record_type === 'activity'

        if (!bizStats[nameKey]) {
          bizStats[nameKey] = { views: 0, favs: 0, social: 0, location: 0, calls: 0 }
        }
        
        if (ev.event_name === 'view_details') {
          bizStats[nameKey].views++
          if (!isActivity) {
            total_biz_views++
          }
        } else if (ev.event_name === 'favorite_add') {
          bizStats[nameKey].favs++
        } else if (ev.event_name === 'social_click') {
          bizStats[nameKey].social++
        } else if (ev.event_name === 'location_click') {
          bizStats[nameKey].location++
        } else if (ev.event_name === 'contact_click') {
          bizStats[nameKey].calls++
        }
      } else if (ev.entity_type === 'other') {
        // FIX: favorite_add/remove events for businesses are logged with entity_type 'other'
        if (ev.event_name === 'favorite_add' && nameKey && bizStats[nameKey]) {
          bizStats[nameKey].favs++
        }

      } else if (ev.entity_type === 'route') {
        // FIX: Process schedule_viewed events into Routes chart
        if (ev.event_name === 'schedule_viewed' && nameKey) {
          if (!stopStats[nameKey]) stopStats[nameKey] = { views: 0 }
          stopStats[nameKey].views++
        }
      }
    }

    // FIX: Build top_stops from route views (sorted desc)
    const top_stops = Object.entries(stopStats)
      .map(([id, data]: any) => ({ id, count: data.views }))
      .sort((a: any, b: any) => b.count - a.count)
      .slice(0, 10)

    stats.value = {
      shuttles: shuttleStats,
      taxis: taxiStats,
      routes: stopStats,
      businesses: bizStats,
      bizMeta,           // hierarchy metadata
      top_stops,
      users: {
        registered_active: userCount || 0,
        patterns: { registered: hourlyRegistered, guests: hourlyGuests }
      },
      summary: {
        total_shuttle_contacts,
        total_biz_views
      }
    }

    // groupedBusinesses computed handles sorting — no flat sort needed

  } catch (error) { console.error('Error fetching analytics:', error); } finally { loading.value = false; }
});

</script>

<style scoped>
.strategic-analytics { padding: 40px 24px 120px; max-width: 1350px; margin: 0 auto; color: var(--text-primary); }
.header-section { margin-bottom: 30px; }
.top-row { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px; }

.download-btn {
  background: rgba(254, 231, 21, 0.1);
  border: 1px solid var(--active-color);
  color: var(--active-color);
  padding: 8px 16px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 0.8rem;
  font-weight: 800;
  cursor: pointer;
  transition: all 0.3s;
}

.download-btn:hover {
  background: var(--active-color);
  color: #101820;
  transform: translateY(-2px);
  box-shadow: 0 4px 15px rgba(254, 231, 21, 0.3);
}
h1 { font-size: 2.2rem; font-weight: 900; margin: 0; }
.subtitle { color: var(--text-secondary); margin-top: 6px; }

/* TABS */
.tabs-control { display: flex; gap: 12px; margin-bottom: 40px; padding-bottom: 20px; border-bottom: 1px solid var(--border-color); }
.tab-btn { background: var(--bg-secondary); border: 1px solid var(--border-color); color: var(--text-secondary); padding: 12px 24px; border-radius: 16px; display: flex; align-items: center; gap: 10px; cursor: pointer; transition: all 0.3s; font-weight: 700; }
.tab-btn.active { background: var(--active-color); color: #101820; border-color: var(--active-color); }
.tab-btn:hover:not(.active) { border-color: var(--active-color); color: var(--active-color); }

/* CONTENT */
.dashboard-layout { display: grid; grid-template-columns: 1fr 340px; gap: 40px; }
.analysis-section { margin-bottom: 60px; }
.section-header { display: flex; align-items: center; gap: 12px; margin-bottom: 20px; }
.section-header h2 { font-size: 1rem; font-weight: 800; text-transform: uppercase; color: var(--text-secondary); }

.side-info { display: flex; flex-direction: column; gap: 16px; }
.info-box { background: var(--bg-secondary); padding: 24px; border-radius: 24px; border: 1px solid var(--border-color); }
.info-box .material-icons { color: #fee715; margin-bottom: 12px; }
.info-box h4 { margin: 0 0 8px; font-weight: 800; color: #fee715; }
.info-box p { font-size: 0.85rem; line-height: 1.6; color: var(--text-secondary); margin: 0; }

/* KPI */
.kpi-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 24px; margin-bottom: 40px; }
.kpi-card { background: var(--card-bg); padding: 24px; border-radius: 24px; border: 1px solid var(--border-color); display: flex; align-items: center; gap: 20px; box-shadow: 0 10px 30px rgba(0,0,0,0.1); }
.kpi-icon { width: 50px; height: 50px; border-radius: 14px; display: flex; align-items: center; justify-content: center; background: rgba(254, 231, 21, 0.1); color: #fee715; }
.kpi-value { display: block; font-size: 2rem; font-weight: 900; }
.kpi-label { font-size: 0.75rem; color: var(--text-secondary); font-weight: 600; text-transform: uppercase; }

/* TABLES & CHARTS */
.chart-container { height: 320px; background: rgba(0,0,0,0.2); border-radius: 24px; padding: 24px; border: 1px solid var(--border-color); }
.chart-container.large { height: 400px; }
.data-table-wrapper { background: var(--card-bg); border-radius: 24px; border: 1px solid var(--border-color); overflow: hidden; }
.data-table { width: 100%; border-collapse: collapse; }
.data-table th { padding: 16px; font-size: 0.7rem; color: var(--text-secondary); text-transform: uppercase; text-align: left; background: rgba(255,255,255,0.02); }
.data-table td { padding: 18px 16px; border-bottom: 1px solid var(--border-color); }

.id-cell { font-family: monospace; color: #fee715; font-weight: 700; }
.progress-bar { width: 100%; height: 6px; background: rgba(255,255,255,0.05); border-radius: 10px; overflow: hidden; }
.progress-fill { height: 100%; background: #fee715; }
.mini-bar { width: 80px; height: 5px; background: rgba(255,255,255,0.05); border-radius: 10px; overflow: hidden; }
.mini-bar .fill { height: 100%; background: #fee715; }

.status-pill { padding: 4px 12px; border-radius: 100px; font-size: 0.7rem; font-weight: 800; }
.status-pill.excellent { background: rgba(16, 185, 129, 0.1); color: #10b981; }
.status-pill.good { background: rgba(59, 130, 246, 0.1); color: #3b82f6; }
.status-pill.low { background: rgba(244, 63, 94, 0.1); color: #f43f5e; }

/* ─── BUSINESS SCORECARDS ─── */
.business-list { display: flex; flex-direction: column; gap: 24px; }

.business-card-analytics {
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 20px;
  padding: 24px;
  display: flex;
  flex-direction: column;
  gap: 20px;
  transition: all 0.3s ease;
}
.business-card-analytics:hover {
  border-color: rgba(254, 231, 21, 0.4);
  box-shadow: 0 8px 30px rgba(0,0,0,0.15);
}

.business-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 16px;
}

.business-title-info {
  display: flex;
  align-items: center;
  gap: 16px;
}
.business-title-info strong {
  font-size: 1.25rem;
  color: var(--text-primary);
}

.biz-icon-box {
  width: 48px;
  height: 48px;
  background: rgba(255,255,255,0.05);
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--text-secondary);
  border: 1px solid rgba(255,255,255,0.05);
}

.business-total-badge {
  background: rgba(254, 231, 21, 0.1);
  color: #fee715;
  padding: 8px 20px;
  border-radius: 100px;
  font-weight: 800;
  font-size: 0.9rem;
  display: flex;
  align-items: center;
  gap: 8px;
  border: 1px solid rgba(254, 231, 21, 0.2);
}
.business-total-badge .material-icons {
  font-size: 18px;
}

.business-details-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
  gap: 16px;
  background: var(--bg-secondary);
  padding: 20px;
  border-radius: 16px;
  border: 1px solid rgba(255,255,255,0.03);
}

.detail-item {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 6px;
}
.detail-item .material-icons {
  font-size: 20px;
  color: var(--text-secondary);
  margin-bottom: 2px;
}
.detail-item .number {
  font-size: 1.5rem;
  font-weight: 800;
  color: var(--text-primary);
  line-height: 1;
}
.detail-item .label {
  font-size: 0.75rem;
  color: var(--text-secondary);
  text-transform: uppercase;
  font-weight: 700;
  letter-spacing: 0.05em;
}

.detail-item.error .material-icons { color: #f43f5e; }
.detail-item.primary .material-icons { color: #3b82f6; }
.detail-item.accent .material-icons { color: #fee715; }
.detail-item.success .material-icons { color: #10b981; }

/* ─── HIERARCHY (Business → Activities) ─── */
.biz-group { display: flex; flex-direction: column; gap: 0; }

/* Parent business has a golden left accent border */
.biz-type-parent {
  border-left: 3px solid rgba(254,231,21,0.6);
  border-radius: 0 20px 20px 20px;
}
.biz-type-label {
  font-size: 0.7rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--text-secondary);
  margin-top: 2px;
}

/* Connector section between parent and activities */
.activities-nest {
  margin-left: 24px;
  border-left: 2px solid rgba(254,231,21,0.2);
  padding-left: 16px;
  margin-top: 0;
  display: flex;
  flex-direction: column;
  gap: 6px;
  padding-bottom: 4px;
}
.activities-nest-label {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 0.72rem;
  font-weight: 800;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: rgba(254,231,21,0.5);
  padding: 10px 0 4px;
}
.activities-nest-label .material-icons { font-size: 16px; }

/* Each activity row */
.activity-analytics-row {
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 14px;
  padding: 12px 16px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
  transition: border-color 0.2s;
}
.activity-analytics-row:hover { border-color: rgba(254,231,21,0.25); }

.act-row-title {
  display: flex;
  align-items: center;
  gap: 10px;
  flex: 1;
  min-width: 0;
}
.act-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: rgba(254,231,21,0.45);
  flex-shrink: 0;
}
.act-name {
  font-size: 0.88rem;
  font-weight: 700;
  color: var(--text-primary);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.act-total-badge {
  font-size: 0.7rem;
  font-weight: 700;
  color: var(--text-secondary);
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 99px;
  padding: 2px 10px;
  white-space: nowrap;
  flex-shrink: 0;
}
.act-row-stats {
  display: flex;
  gap: 8px;
  flex-shrink: 0;
  flex-wrap: wrap;
}
.act-stat {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 0.78rem;
  font-weight: 700;
  color: var(--text-secondary);
  background: var(--card-bg);
  border: 1px solid var(--border-color);
  border-radius: 8px;
  padding: 4px 8px;
}
.act-stat .material-icons { font-size: 13px; }

/* SEARCH BOX */
.search-box {
  display: flex;
  align-items: center;
  gap: 8px;
  background: var(--bg-secondary);
  border: 1px solid var(--border-color);
  border-radius: 12px;
  padding: 8px 12px;
  flex: 1;
  max-width: 320px;
}
.search-box:focus-within {
  border-color: var(--active-color);
}
.search-box .material-icons {
  color: var(--text-secondary);
  font-size: 20px;
}
.search-box input {
  background: transparent;
  border: none;
  color: var(--text-primary);
  width: 100%;
  outline: none;
  font-size: 0.9rem;
}
.search-box input::placeholder {
  color: var(--text-secondary);
  opacity: 0.7;
}
.search-box .clear-btn {
  background: transparent;
  border: none;
  padding: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  color: var(--text-secondary);
}
.search-box .clear-btn:hover {
  color: var(--active-color);
}

/* EXPIRED BADGE */
.expired-badge {
  background: rgba(244, 63, 94, 0.15);
  color: #f43f5e;
  border: 1px solid rgba(244, 63, 94, 0.3);
  font-size: 0.65rem;
  font-weight: 800;
  padding: 4px 8px;
  border-radius: 99px;
  text-transform: uppercase;
  letter-spacing: 0.05em;
}
.expired-badge.mini {
  padding: 2px 6px;
  font-size: 0.6rem;
}

/* ANIMATIONS */
.animate-fade { animation: fadeIn 0.4s ease-out; }
@keyframes fadeIn { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
.spin { animation: spin 2s linear infinite; }
@keyframes spin { from { transform: rotate(0deg); } to { transform: rotate(360deg); } }

@media (max-width: 1100px) { .dashboard-layout { grid-template-columns: 1fr; } .side-info { order: 2; } }
</style>

