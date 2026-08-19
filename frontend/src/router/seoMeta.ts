/**
 * SEO por ruta para la SPA.
 *
 * La app es una SPA de Vite/Vue sin SSR: index.html es un único documento estático
 * servido para todas las rutas. Esto actualiza document.title, meta description,
 * canonical y OG/Twitter en cada navegación para que Googlebot (que sí ejecuta JS)
 * vea contenido diferenciado por página. Los crawlers que NO ejecutan JS (Facebook,
 * WhatsApp, X/Twitter al generar previews de link) seguirán viendo siempre los tags
 * estáticos de index.html — esa es una limitación conocida de las SPA sin SSR/prerender.
 */
import type { RouteLocationNormalized } from 'vue-router'

const SITE_URL = 'https://sibpanama.com'

const DEFAULT_TITLE = 'SIB Panamá | Turismo, transporte y experiencias en Panamá'
const DEFAULT_DESCRIPTION =
  'SIB Panamá es una plataforma de movilidad y turismo: rastrea tu bus en tiempo real, descubre actividades, eventos y experiencias locales en Panamá.'

interface RouteSeo {
  title: string
  description: string
}

const ROUTE_SEO: Record<string, RouteSeo> = {
  landing: {
    title: DEFAULT_TITLE,
    description: DEFAULT_DESCRIPTION,
  },
  map: {
    title: 'SIB Panamá | Mapa de transporte en tiempo real en Boquete',
    description:
      'Sigue tu bus en tiempo real en Boquete, Panamá: ubicación en vivo, tiempos de llegada y paradas cercanas.',
  },
  home: {
    title: 'SIB Panamá | Movilidad y experiencias en Boquete',
    description:
      'Horarios de transporte, actividades destacadas y viajes turísticos en Boquete, Panamá.',
  },
  routes: {
    title: 'SIB Panamá | Rutas de transporte en Boquete, Panamá',
    description: 'Consulta las rutas de transporte público disponibles en Boquete, Panamá.',
  },
  schedules: {
    title: 'SIB Panamá | Horarios de transporte en Boquete, Panamá',
    description: 'Revisa los horarios de buses y transporte local en Boquete, Panamá.',
  },
  ViajesTuristicos: {
    title: 'SIB Panamá | Viajes turísticos y shuttles en Panamá',
    description:
      'Encuentra shuttles y viajes turísticos para explorar Boquete y sus alrededores, Panamá.',
  },
  TaxisLocales: {
    title: 'SIB Panamá | Taxis y transporte local en Boquete, Panamá',
    description: 'Contacta taxis y transporte privado local en Boquete, Panamá.',
  },
  discover: {
    title: 'SIB Panamá | Lugares, actividades y eventos en Panamá',
    description:
      'Descubre actividades, gastronomía, cultura y naturaleza cerca de ti en Boquete, Panamá.',
  },
  coupons: {
    title: 'SIB Panamá | Cupones y ofertas locales en Panamá',
    description: 'Aprovecha descuentos y promociones de negocios locales en Boquete, Panamá.',
  },
  'privacy-policy': {
    title: 'SIB Panamá | Política de Privacidad',
    description: 'Cómo SIB Panamá recopila, usa y protege tus datos personales y de geolocalización.',
  },
  terms: {
    title: 'SIB Panamá | Términos de Servicio',
    description: 'Condiciones de uso de la plataforma SIB Panamá.',
  },
  contact: {
    title: 'SIB Panamá | Contacto',
    description: 'Contacta al equipo de SIB Panamá o súmate como transportista o negocio local.',
  },
}

function upsertMeta(attr: 'name' | 'property', key: string, content: string) {
  let el = document.querySelector<HTMLMetaElement>(`meta[${attr}="${key}"]`)
  if (!el) {
    el = document.createElement('meta')
    el.setAttribute(attr, key)
    document.head.appendChild(el)
  }
  el.setAttribute('content', content)
}

export function applyRouteSeo(to: RouteLocationNormalized) {
  const seo = (to.name && ROUTE_SEO[to.name as string]) || null
  const title = seo?.title ?? DEFAULT_TITLE
  const description = seo?.description ?? DEFAULT_DESCRIPTION
  const url = `${SITE_URL}${to.path}`

  document.title = title
  upsertMeta('name', 'description', description)
  upsertMeta('property', 'og:title', title)
  upsertMeta('property', 'og:description', description)
  upsertMeta('property', 'og:url', url)
  upsertMeta('name', 'twitter:title', title)
  upsertMeta('name', 'twitter:description', description)

  let canonical = document.querySelector<HTMLLinkElement>('link[rel="canonical"]')
  if (!canonical) {
    canonical = document.createElement('link')
    canonical.setAttribute('rel', 'canonical')
    document.head.appendChild(canonical)
  }
  canonical.setAttribute('href', url)
}
