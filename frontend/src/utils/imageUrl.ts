import { API_URL } from '@/services/apiClient'

/**
 * Returns a full URL for an image path.
 * Handles null/undefined paths, absolute URLs, and relative backend paths.
 */
export function getImageUrl(path?: string | null, type: 'taxi' | 'shuttle' | 'business' | 'coupon' = 'business') {
    if (!path) {
        const defaultNames: Record<string, string> = {
            taxi: 'Taxi',
            shuttle: 'Transporte',
            business: 'Negocio',
            coupon: 'Oferta'
        }
        const name = defaultNames[type] || 'SIBU'
        return `https://ui-avatars.com/api/?name=${name}&background=fee715&color=101820&size=256&bold=true`
    }

    if (path.startsWith('http')) {
        return path
    }

    // Ensure path starts with / for joining with API_URL
    const cleanPath = path.startsWith('/') ? path : `/${path}`

    // Ensure API_URL includes protocol if missing (safety check)
    let cleanBaseUrl = API_URL.trim()
    if (!cleanBaseUrl.startsWith('http')) {
        cleanBaseUrl = `https://${cleanBaseUrl}`
    }

    // Remove trailing slash from base URL
    if (cleanBaseUrl.endsWith('/')) {
        cleanBaseUrl = cleanBaseUrl.slice(0, -1)
    }

    return `${cleanBaseUrl}${cleanPath}`
}
