/** Service for shuttle-related API calls (Intercity/Tourism) */
import { supabase } from '@/supabase'
import type { Shuttle } from '@/types'

export interface ShuttleFilters {
    origin?: string
    destination?: string
    company_name?: string
    trip_type?: string
    is_active?: boolean
}

const SHUTTLE_FIELDS = 'id, route_name, description, origin, destination, vehicle_type, company_name, trip_type, price_per_person, price_private_trip, estimated_duration, departure_times, contact_whatsapp, phone_number, english_speaking, image_url, video_url, category, is_active, created_at, updated_at'

export const shuttlesService = {
    /** Get all shuttles with optional filters */
    async getAllShuttles(filters?: ShuttleFilters): Promise<Shuttle[]> {
        let query = supabase.from('shuttles').select(SHUTTLE_FIELDS)

        if (filters?.origin) query = query.eq('origin', filters.origin)
        if (filters?.destination) query = query.eq('destination', filters.destination)
        if (filters?.company_name) query = query.eq('company_name', filters.company_name)
        if (filters?.trip_type) query = query.eq('trip_type', filters.trip_type)
        if (filters?.is_active !== undefined) query = query.eq('is_active', filters.is_active)

        const { data, error } = await query
        if (error) throw new Error(error.message)
        return data as Shuttle[]
    },

    /** Get a single shuttle by ID */
    async getShuttleById(id: string): Promise<Shuttle> {
        const { data, error } = await supabase.from('shuttles').select(SHUTTLE_FIELDS).eq('id', id).single()
        if (error) throw new Error(error.message)
        return data as Shuttle
    },

    /** Update an existing shuttle */
    async updateShuttle(id: string, payload: Partial<Shuttle>): Promise<Shuttle> {
        const { data, error } = await supabase.from('shuttles').update(payload).eq('id', id).select().single()
        if (error) throw new Error(error.message)
        return data as Shuttle
    },
}
