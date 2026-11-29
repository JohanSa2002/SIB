import { supabase } from '@/supabase'
import { getCurrentUserId } from '@/utils/authUser'

export interface LoginResponse {
    access_token: string
    token_type: string
    role: string
    full_name: string
    profile_photo_url?: string
}

export const authService = {
    async login(params: { email: string; password: string; keep_session?: boolean }) {
        const { data, error } = await supabase.auth.signInWithPassword({
            email: params.email,
            password: params.password,
        })
        if (error) throw new Error(error.message)
        return data
    },

    async registerPassenger(userData: any) {
        const { data, error } = await supabase.auth.signUp({
            email: userData.email,
            password: userData.password,
            options: {
                data: {
                    full_name: userData.full_name,
                    role: 'PASSENGER'
                }
            }
        })
        if (error) throw new Error(error.message)
        return data
    },

    async registerDriver(formData: FormData) {
        // Handle file uploads (e.g. photo_url, vehicle_photo_url)
        // Save auth user
        const { data: authData, error: authError } = await supabase.auth.signUp({
            email: formData.get('email') as string,
            password: formData.get('password') as string,
            options: {
                data: {
                    full_name: formData.get('full_name') as string,
                    role: 'DRIVER'
                }
            }
        })

        if (authError) throw new Error(authError.message)

        // Let the postgres trigger handle the base users row. 
        // We could insert the driver profile here, but we will leave this logic simplified for now.
        return authData
    },

    async getCurrentUser() {
        const userId = await getCurrentUserId()
        if (!userId) return null

        // Fetch additional custom fields from our public database wrapper
        const { data: publicUser } = await supabase
            .from('users')
            .select('*')
            .eq('id', userId)
            .single()

        return publicUser
    },

    async updateMe(formData: FormData) {
        const userId = await getCurrentUserId()
        if (!userId) throw new Error("No user logged in")

        // La contraseña la gestiona Supabase Auth, no existe en la tabla users.
        // Se cambia primero: si la rechaza, no se guarda nada a medias.
        const password = formData.get('password')
        if (typeof password === 'string' && password) {
            const { error: passwordError } = await supabase.auth.updateUser({ password })
            if (passwordError) throw new Error(passwordError.message)
        }

        const payload: any = {}
        formData.forEach((value, key) => {
            if (value instanceof File || key === 'password') return
            if (value !== 'null' && value !== '') payload[key] = value
        })

        const photoFile = formData.get('profile_photo')
        if (photoFile instanceof File) {
            const fileExt = photoFile.name.split('.').pop()
            const filePath = `profiles/${userId}-${Date.now()}.${fileExt}`
            const { error: upErr } = await supabase.storage.from('uploads').upload(filePath, photoFile, { cacheControl: '31536000' })
            if (upErr) throw new Error(upErr.message)
            const { data: urlData } = supabase.storage.from('uploads').getPublicUrl(filePath)
            payload.profile_photo_url = urlData.publicUrl
        }

        const { data, error } = await supabase
            .from('users')
            .update(payload)
            .eq('id', userId)
            .select()
            .single()

        if (error) throw new Error(error.message)
        return data
    },

    async logout() {
        await supabase.auth.signOut()
        localStorage.clear()
    },

    getApiUrl() {
        return 'Supabase (Nativo)'
    }
}
