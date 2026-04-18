/** Service for business-related API calls */
import { supabase } from '@/supabase'
import type { Business } from '@/types'

const SELECT_FIELDS = 'id, record_type, name, name_en, address, phone, image_url, social_media, category, latitude, longitude, area, description, description_en, website, supplier_name, supplier_description, supplier_description_en, schedule, whatsapp, instagram, facebook, gallery_images, updated_at, is_featured, parent_business_id, start_date, end_date'

export const businessService = {
    /** Helper to upload file to supabase storage */
    async uploadImage(file: File): Promise<string> {
        const fileExt = file.name.split('.').pop()
        const fileName = `${Math.random()}-${Date.now()}.${fileExt}`
        const filePath = `businesses/${fileName}`

        const { error } = await supabase.storage.from('uploads').upload(filePath, file)
        if (error) throw new Error(error.message)

        const { data } = supabase.storage.from('uploads').getPublicUrl(filePath)
        return data.publicUrl
    },

    /** Get all records (businesses + activities) */
    async getAllBusinesses(): Promise<Business[]> {
        const { data, error } = await supabase.from('businesses').select(SELECT_FIELDS)
        if (error) throw new Error(error.message)
        return data as Business[]
    },

    /** Get only activities (for Discover) */
    async getActivities(): Promise<Business[]> {
        const { data, error } = await supabase
            .from('businesses')
            .select(SELECT_FIELDS)
            .eq('record_type', 'activity')
        if (error) throw new Error(error.message)
        return data as Business[]
    },

    /** Get activities linked to a specific business */
    async getActivitiesByBusiness(businessId: string): Promise<Business[]> {
        const { data, error } = await supabase
            .from('businesses')
            .select(SELECT_FIELDS)
            .eq('record_type', 'activity')
            .eq('parent_business_id', businessId)
        if (error) throw new Error(error.message)
        return data as Business[]
    },

    /** Get a single business by ID */
    async getBusiness(id: string): Promise<Business> {
        const { data, error } = await supabase.from('businesses').select(SELECT_FIELDS).eq('id', id).single()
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

        const { data, error } = await supabase.from('businesses').insert([payload]).select(SELECT_FIELDS).single()
        if (error) throw new Error(error.message)
        return data as Business
    },

    /** Update an existing business */
    async updateBusiness(id: string, businessData: FormData): Promise<Business> {
        const { payload, fileUpload } = this._parseFormData(businessData)

        if (fileUpload) {
            payload.image_url = await this.uploadImage(fileUpload)
        }

        const { data, error } = await supabase.from('businesses').update(payload).eq('id', id).select(SELECT_FIELDS).single()
        if (error) throw new Error(error.message)
        return data as Business
    },

    /** Delete a business */
    async deleteBusiness(id: string): Promise<void> {
        const { error } = await supabase.from('businesses').delete().eq('id', id)
        if (error) throw new Error(error.message)
    },
}
