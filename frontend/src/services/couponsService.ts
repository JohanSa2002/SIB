/** Service for coupon-related API calls */
import { supabase } from '@/supabase'
import type { Coupon } from '@/types'
import { getCurrentUserId } from '@/utils/authUser'

export interface CouponFilters {
    category?: string
    is_active?: boolean
    active_only?: boolean
}

// Explicit column lists avoid overfetching: coupon cards only ever render
// business.name/address, not the full businesses row (gallery_images, both
// description locales, supplier fields, etc.)
const COUPON_FIELDS = 'id, business_id, title, description, image_url, video_url, social_media, terms, discount_percentage, discount_amount, category, valid_from, valid_until, is_active, created_at, updated_at'
const COUPON_WITH_BUSINESS = `${COUPON_FIELDS}, business:businesses(id, name, address)`

export const couponsService = {
    /** Get all coupons with optional filters */
    async getAllCoupons(filters?: CouponFilters): Promise<Coupon[]> {
        let query = supabase.from('coupons').select(COUPON_WITH_BUSINESS)

        if (filters?.category) query = query.eq('category', filters.category)
        if (filters?.is_active !== undefined) query = query.eq('is_active', filters.is_active)
        if (filters?.active_only !== undefined && filters.active_only) {
            query = query.eq('is_active', true)
        }

        const { data, error } = await query
        if (error) throw new Error(error.message)
        // Sin tipos generados, Supabase infiere `business` como arreglo aunque llega como objeto
        return data as unknown as Coupon[]
    },

    /** Get a single coupon by ID */
    async getCouponById(id: string): Promise<Coupon> {
        const { data, error } = await supabase.from('coupons').select(COUPON_WITH_BUSINESS).eq('id', id).single()
        if (error) throw new Error(error.message)
        return data as unknown as Coupon
    },

    /** Create a new coupon */
    async createCoupon(coupon: Omit<Coupon, 'id' | 'created_at' | 'updated_at'>): Promise<Coupon> {
        // Prevent sending nested business properties over insert
        const { business, business_name, business_address, business_phone, created_at, updated_at, id, ...payload } = coupon as any
        const { data, error } = await supabase.from('coupons').insert([payload]).select().single()
        if (error) throw new Error(error.message)
        return data as Coupon
    },

    /** Update an existing coupon */
    async updateCoupon(id: string, coupon: Partial<Coupon>): Promise<Coupon> {
        const { business, business_name, business_address, business_phone, created_at, updated_at, id: _id, ...payload } = coupon as any
        const { data, error } = await supabase.from('coupons').update(payload).eq('id', id).select().single()
        if (error) throw new Error(error.message)
        return data as Coupon
    },

    /** Delete a coupon */
    async deleteCoupon(id: string): Promise<void> {
        const { error } = await supabase.from('coupons').delete().eq('id', id)
        if (error) throw new Error(error.message)
    },

    /** Claim a coupon */
    async claimCoupon(id: string): Promise<any> {
        const userId = await getCurrentUserId()
        if (!userId) throw new Error('User not logged in.')

        const claimPayload = {
            user_id: userId,
            coupon_id: id,
            status: 'claimed',
            redemption_code: Math.random().toString(36).substring(2, 8).toUpperCase()
        }

        const { data, error } = await supabase.from('user_coupons').insert([claimPayload]).select().single()
        // If error code is duplicate, it means they already claimed it (handled properly).
        if (error) throw error

        return data
    },

    /** Get current user's claimed coupons */
    async getMyCoupons(): Promise<any[]> {
        const userId = await getCurrentUserId()
        if (!userId) return []

        const { data, error } = await supabase
            .from('user_coupons')
            .select(`id, user_id, coupon_id, status, redemption_code, claimed_at, redeemed_at, coupon:coupons(${COUPON_WITH_BUSINESS})`)
            .eq('user_id', userId)

        if (error) throw new Error(error.message)
        return data || []
    },

    /** Validate a coupon by code (merchants/drivers only) */
    async validateCoupon(code: string): Promise<any> {
        const { data, error } = await supabase
            .from('user_coupons')
            .update({ status: 'redeemed', redeemed_at: new Date().toISOString() })
            .eq('redemption_code', code)
            .select()
            .single()

        if (error) throw new Error(error.message)
        if (!data) throw new Error('Invalid code or already redeemed.')
        return data
    }
}
