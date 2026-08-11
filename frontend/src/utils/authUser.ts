import { supabase } from '@/supabase'
import { useAuthStore } from '@/stores/auth'

/**
 * Returns the current user's id, preferring the session already held in
 * Pinia (populated by the onAuthStateChange listener) to avoid a redundant
 * network round-trip to Supabase Auth on every call. Falls back to a live
 * getUser() call if the store hasn't hydrated yet.
 */
export async function getCurrentUserId(): Promise<string | null> {
    const authStore = useAuthStore()
    const cachedId = authStore.userSession?.user?.id
    if (cachedId) return cachedId

    const { data } = await supabase.auth.getUser()
    return data.user?.id ?? null
}
