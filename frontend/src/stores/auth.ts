import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { supabase } from '@/supabase'

export const useAuthStore = defineStore('auth', () => {
    const userSession = ref<any>(null)
    const userProfile = ref<any>(null)

    const isAuthenticated = computed(() => !!userSession.value)

    // El rol sale SOLO de la tabla `users`: user_metadata lo puede editar el propio usuario
    const role = computed<string | undefined>(() => userProfile.value?.role)
    const userName = computed(() => userProfile.value?.full_name || userSession.value?.user?.user_metadata?.full_name)

    const isAdmin = computed(() => role.value?.toUpperCase() === 'ADMIN')
    const isDriver = computed(() => role.value?.toUpperCase() === 'DRIVER')
    const isPromoter = computed(() => role.value?.toUpperCase() === 'PROMOTER')
    const isPassenger = computed(() => !role.value || role.value?.toUpperCase() === 'PASSENGER')

    let pendingProfile: { userId: string; request: Promise<void> } | null = null

    /** Carga el perfil desde la base. Reutiliza la petición en curso del mismo usuario. */
    function loadProfile(): Promise<void> {
        const userId: string | undefined = userSession.value?.user?.id
        if (!userId) return Promise.resolve()
        if (pendingProfile?.userId === userId) return pendingProfile.request

        const request = (async () => {
            // Timeout de seguridad: si la red está inestable al despertar,
            // no bloquear indefinidamente
            const timeout = new Promise<null>((resolve) => setTimeout(() => resolve(null), 10000))
            const profileFetch = (async () => {
                try {
                    const { data } = await supabase.from('users').select('*').eq('id', userId).single()
                    return data ?? null
                } catch {
                    return null
                }
            })()

            const data = await Promise.race([profileFetch, timeout])
            // Ignorar la respuesta si mientras tanto cambió la sesión
            if (data && userSession.value?.user?.id === userId) userProfile.value = data
        })().finally(() => {
            if (pendingProfile?.request === request) pendingProfile = null
        })

        pendingProfile = { userId, request }
        return request
    }

    /** Espera el perfil del usuario actual, cargándolo solo si falta */
    async function ensureProfile(): Promise<void> {
        const userId = userSession.value?.user?.id
        if (userId && userProfile.value?.id !== userId) await loadProfile()
    }

    /** Listens for Supabase Auth state changes */
    supabase.auth.onAuthStateChange((event, session) => {
        userSession.value = session

        if (!session?.user) {
            userProfile.value = null
            return
        }
        if (userProfile.value && userProfile.value.id !== session.user.id) userProfile.value = null

        // Cargar perfil solo en inicio de sesión real, NO en cada token refresh.
        // Cuando la pantalla se apaga y vuelve, Supabase re-emite TOKEN_REFRESHED.
        // Si se re-fetchea el perfil en ese momento, la red puede estar inestable
        // y el fetch queda colgado, re-disparando todos los watchers de
        // auto_location y autenticación.
        if (event === 'SIGNED_IN' || event === 'INITIAL_SESSION') {
            // Fuera del callback: consultar Supabase dentro de él puede bloquear la sesión
            setTimeout(() => loadProfile(), 0)
        }
    })

    async function login(email: string, pass: string, keepSession: boolean = false) {
        const { data, error } = await supabase.auth.signInWithPassword({ email, password: pass })
        if (error) throw new Error(error.message)

        if (data.user) {
            // Manejo de persistencia: Si el usuario NO quiere mantener sesión iniciada,
            // movemos el token de localStorage a sessionStorage.
            if (!keepSession) {
                const storageKey = `sb-bjgixlugjzsccazdfmph-auth-token`
                const sessionData = localStorage.getItem(storageKey)
                if (sessionData) {
                    sessionStorage.setItem(storageKey, sessionData)
                    localStorage.removeItem(storageKey)
                }
            }

            userSession.value = data.session
            // La pantalla de login redirige según el rol: hay que tenerlo antes de volver
            await loadProfile()
        }
    }

    async function register(email: string, pass: string, fullName: string, autoLocation: boolean = false) {
        console.log('Realizando signUp en Supabase...')
        const { data, error } = await supabase.auth.signUp({
            email,
            password: pass,
            options: {
                data: {
                    full_name: fullName,
                    auto_location: autoLocation
                }
            }
        })

        if (error) throw new Error(error.message)

        // Supabase retorna sesión inmediata si auto-confirm está activado.
        if (data.session && data.user) {
            userSession.value = data.session
            await loadProfile()
        }
    }

    async function loginWithGoogle() {
        const { error } = await supabase.auth.signInWithOAuth({
            provider: 'google',
            options: {
                redirectTo: `${window.location.origin}/auth/callback`
            }
        })
        if (error) throw new Error(error.message)
        // Supabase redirige el navegador a Google y, al volver, a /auth/callback.
        // La sesión se restaura ahí vía onAuthStateChange (evento SIGNED_IN de arriba).
    }

    function logout() {
        // Limpiar estado de Pinia inmediatamente
        userSession.value = null
        userProfile.value = null

        // Limpiar TODA la sesión del navegador sin esperar a Supabase
        localStorage.clear()
        sessionStorage.clear()

        // Limpiar IndexedDB donde Supabase guarda tokens
        try {
            indexedDB.deleteDatabase('supabase-js-auth')
            indexedDB.deleteDatabase('supabase')
        } catch (_) { }

        // Llamar signOut en background (sin await - no bloqueamos)
        supabase.auth.signOut().catch(() => { })

        // Redirigir forzando recarga completa del navegador
        window.location.replace('/login')
    }

    async function updateProfile(updates: any) {
        if (!userSession.value?.user?.id) return

        const { error } = await supabase
            .from('users')
            .update(updates)
            .eq('id', userSession.value.user.id)

        if (!error) {
            userProfile.value = { ...userProfile.value, ...updates }
        } else {
            console.error('SIB | Error al actualizar perfil:', error)
        }
    }

    return {
        userSession,
        userProfile,
        role,
        userName,
        isAuthenticated,
        isAdmin,
        isDriver,
        isPromoter,
        isPassenger,
        ensureProfile,
        login,
        register,
        loginWithGoogle,
        logout,
        updateProfile
    }
})
