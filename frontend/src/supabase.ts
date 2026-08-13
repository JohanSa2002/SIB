import { createClient } from '@supabase/supabase-js'

export const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL
export const SUPABASE_ANON_KEY = import.meta.env.VITE_SUPABASE_ANON_KEY

if (!SUPABASE_URL || !SUPABASE_ANON_KEY) {
    const errorMsg = 'SIB | ERROR: Credenciales de Supabase no encontradas en las variables de entorno (.env).'
    console.error(errorMsg, {
        url: !!SUPABASE_URL,
        key: !!SUPABASE_ANON_KEY
    })
    // En desarrollo, mostramos una alerta para que el usuario sepa qué falta inmediatamente
    if (import.meta.env.DEV && typeof window !== 'undefined') {
        alert(errorMsg)
    }
}

// SIB | Hybrid Storage: Maneja persistencia según la voluntad del usuario
const authStorage = {
    getItem: (key: string) => localStorage.getItem(key) || sessionStorage.getItem(key),
    setItem: (key: string, val: string) => {
        // Si ya existe en sessionStorage, seguimos guardando allí (no persistente)
        if (sessionStorage.getItem(key)) {
            sessionStorage.setItem(key, val)
        } else {
            // Por defecto guardamos en localStorage (persistente)
            localStorage.setItem(key, val)
        }
    },
    removeItem: (key: string) => {
        localStorage.removeItem(key)
        sessionStorage.removeItem(key)
    }
}

export const supabase = createClient(SUPABASE_URL || '', SUPABASE_ANON_KEY || '', {
    auth: {
        storage: authStorage as any,
        autoRefreshToken: true,
        persistSession: true,
        // PKCE explícito (no depender del default del SDK) para que el callback
        // de OAuth reciba siempre `?code=` de forma predecible entre entornos.
        flowType: 'pkce',
        // Desactivado a propósito: si el SDK detectara y canjeara el `code` de la
        // URL automáticamente en su init, competiría con el canje explícito que
        // hace AuthCallback.vue (exchangeCodeForSession). El código PKCE es de un
        // solo uso, así que ese doble canje falla de forma intermitente y confusa.
        // AuthCallback.vue es el único responsable de procesar `/auth/callback`.
        detectSessionInUrl: false
    }
})
