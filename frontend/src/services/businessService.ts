/** Service for business-related API calls */
import { supabase } from '@/supabase'
import type { Business } from '@/types'

const LIST_SELECT_FIELDS = 'id, record_type, name, name_en, address, phone, image_url, video_url, category, latitude, longitude, area, updated_at, is_featured, parent_business_id, activity_type, start_date, end_date, recurrence_day, start_time, end_time'
const DETAIL_SELECT_FIELDS = 'id, record_type, name, name_en, address, phone, image_url, video_url, social_media, category, latitude, longitude, area, description, description_en, website, supplier_name, supplier_description, supplier_description_en, schedule, whatsapp, instagram, facebook, gallery_images, updated_at, is_featured, parent_business_id, activity_type, start_date, end_date, recurrence_day, start_time, end_time'
export const businessService = {
    /** Helper to upload file to supabase storage */
    async uploadImage(file: File): Promise<string> {
        const fileExt = file.name.split('.').pop()
        const fileName = `${Math.random()}-${Date.now()}.${fileExt}`
        const filePath = `businesses/${fileName}`

        const { error } = await supabase.storage.from('uploads').upload(filePath, file, { cacheControl: '31536000' })
        if (error) throw new Error(error.message)

        const { data } = supabase.storage.from('uploads').getPublicUrl(filePath)
        return data.publicUrl
    },

    /** Get all records (businesses + activities) */
    async getAllBusinesses(): Promise<Business[]> {
        const { data, error } = await supabase.from('businesses').select(LIST_SELECT_FIELDS)
        if (error) throw new Error(error.message)
        return data as Business[]
    },

    /** Get only active activities (for Discover).
     *  - once:   end_date >= today (or end_date is null and start_date >= today)
     *  - weekly: always visible unless end_date is set and already passed
     */
    async getActivities(): Promise<Business[]> {
        const today = new Date().toLocaleDateString('sv-SE') // Local YYYY-MM-DD
        const { data, error } = await supabase
            .from('businesses')
            .select(LIST_SELECT_FIELDS)
            .eq('record_type', 'activity')
            .or(
                // weekly with no expiry OR weekly not yet expired
                `activity_type.eq.weekly,` +
                // once: end_date present and not past
                `and(activity_type.eq.once,end_date.gte.${today}),` +
                // once: no end_date but start_date is today or future
                `and(activity_type.eq.once,end_date.is.null,start_date.gte.${today})`
            )
        if (error) throw new Error(error.message)
        // For weekly: filter out those whose end_date (expiry) has already passed
        const active = (data as Business[]).filter(b => {
            if (b.activity_type === 'weekly') return !b.end_date || b.end_date >= today
            return true
        })
        return active
    },

    /** Get active activities linked to a specific business */
    async getActivitiesByBusiness(businessId: string): Promise<Business[]> {
        const today = new Date().toLocaleDateString('sv-SE') // Local YYYY-MM-DD
        const { data, error } = await supabase
            .from('businesses')
            .select(LIST_SELECT_FIELDS)
            .eq('record_type', 'activity')
            .eq('parent_business_id', businessId)
            .or(
                `activity_type.eq.weekly,` +
                `and(activity_type.eq.once,end_date.gte.${today}),` +
                `and(activity_type.eq.once,end_date.is.null,start_date.gte.${today})`
            )
        if (error) throw new Error(error.message)
        const active = (data as Business[]).filter(b => {
            if (b.activity_type === 'weekly') return !b.end_date || b.end_date >= today
            return true
        })
        return active
    },

    /** Get a single business by ID */
    async getBusiness(id: string): Promise<Business> {
        const { data, error } = await supabase.from('businesses').select(DETAIL_SELECT_FIELDS).eq('id', id).single()
        if (error) throw new Error(error.message)
        return data as Business
    },

    /** Parse FormData into a payload object, handling gallery_images JSON */
    _parseFormData(businessData: FormData): { payload: any; fileUpload: File | null } {
        const payload: any = {}
        let fileUpload: File | null = null

        businessData.forEach((value, key) => {
            if ((key === 'file' || key === 'image') && value instanceof File) {
                fileUpload = value
            } else if (key === 'video' && value instanceof File) {
                // Handled separately in create/update if we want custom logic, 
                // but let's just make it available
                payload['video_file'] = value
            } else if (key === 'gallery_images' && typeof value === 'string') {
                // Comes as JSON string from the form
                try { payload[key] = JSON.parse(value) } catch { /* ignore */ }
            } else if (key !== 'file' && key !== 'image') {
                if (value === 'null') {
                    payload[key] = null
                } else if (value === 'true') {
                    payload[key] = true
                } else if (value === 'false') {
                    payload[key] = false
                } else if (value !== '') {
                    payload[key] = value
                }
            }
        })

        return { payload, fileUpload }
    },

    /** Create a new business */
    async createBusiness(businessData: FormData): Promise<Business> {
        const { payload, fileUpload } = this._parseFormData(businessData)

        if (fileUpload) {
            payload.image_url = await this.uploadImage(fileUpload)
        }
        if (payload.video_file) {
            payload.video_url = await this.uploadImage(payload.video_file)
            delete payload.video_file
        }

        const { data, error } = await supabase.from('businesses').insert([payload]).select(DETAIL_SELECT_FIELDS).single()
        if (error) throw new Error(error.message)
        return data as Business
    },

    /** Update an existing business */
    async updateBusiness(id: string, businessData: FormData): Promise<Business> {
        const { payload, fileUpload } = this._parseFormData(businessData)

        if (fileUpload) {
            payload.image_url = await this.uploadImage(fileUpload)
        }
        if (payload.video_file) {
            payload.video_url = await this.uploadImage(payload.video_file)
            delete payload.video_file
        }

        const { data, error } = await supabase.from('businesses').update(payload).eq('id', id).select(DETAIL_SELECT_FIELDS).single()
        if (error) throw new Error(error.message)
        return data as Business
    },

    /** Delete a business */
    async deleteBusiness(id: string): Promise<void> {
        const { error } = await supabase.from('businesses').delete().eq('id', id)
        if (error) throw new Error(error.message)
    },
}
