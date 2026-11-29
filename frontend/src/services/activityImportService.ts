/** Importación de actividades desde páginas web (Edge Function + AgentQL) */
import { FunctionsHttpError } from '@supabase/supabase-js'
import { supabase } from '@/supabase'
import type { Business } from '@/types'

export interface ExtractedActivity {
    name: string
    description: string | null
    start_date: string | null
    end_date: string | null
    start_time: string | null
    end_time: string | null
    location: string | null
    organizer: string | null
    image_url: string | null
    link: string | null
}

export type NewActivity = Omit<Business, 'id' | 'created_at' | 'updated_at'>

export const activityImportService = {
    /** Pide a la Edge Function que extraiga las actividades de una página */
    async extract(url: string): Promise<ExtractedActivity[]> {
        const { data, error } = await supabase.functions.invoke('extract-activities', { body: { url } })
        if (error) {
            // El mensaje útil viene en el cuerpo de la respuesta de la función
            if (error instanceof FunctionsHttpError) {
                const body = await error.context.json().catch(() => null)
                if (body?.error) throw new Error(body.error)
            }
            throw new Error('No se pudo contactar la función de importación. ¿Ya está desplegada?')
        }
        return data.activities as ExtractedActivity[]
    },

    /** Nombre y fecha de las actividades guardadas, para detectar repetidas */
    async getExisting(): Promise<Pick<Business, 'name' | 'start_date'>[]> {
        const { data, error } = await supabase
            .from('businesses')
            .select('name, start_date')
            .eq('record_type', 'activity')
        if (error) throw new Error(error.message)
        return data
    },

    /** Guarda en bloque las actividades aprobadas por el admin */
    async save(activities: NewActivity[]): Promise<void> {
        const { error } = await supabase.from('businesses').insert(activities)
        if (error) throw new Error(error.message)
    },
}
