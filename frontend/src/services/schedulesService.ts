import { supabase } from '@/supabase';
import type { BusTier } from '@/types';

// El enum busscheduletype en la BD quedó con "HOLIDAY" en mayúsculas por una
// migración inconsistente (weekday/weekend/todos sí son minúsculas). Se
// normaliza aquí para que el resto de la app siga usando 'holiday' en minúscula.
function toDbScheduleType(scheduleType: string) {
    return scheduleType === 'holiday' ? 'HOLIDAY' : scheduleType
}
function fromDbScheduleType<T extends { schedule_type?: string }>(row: T): T {
    if (row?.schedule_type === 'HOLIDAY') return { ...row, schedule_type: 'holiday' }
    return row
}

export const schedulesService = {
    async getRouteSchedules(routeId: string, onlyPublished = true, busTier?: BusTier) {
        let query = supabase.from('bus_schedules')
            .select('*')
            .eq('route_id', routeId)
            .order('departure_time', { ascending: true })

        if (onlyPublished) query = query.eq('is_published', true)
        if (busTier) query = query.eq('bus_tier', busTier)
        const { data, error } = await query
        if (error) throw new Error(error.message)
        return (data || []).map(fromDbScheduleType)
    },

    async getStopSchedules(stopId: string, onlyPublished = true) {
        // Get routes passing through this stop, then get their schedules
        const { data: routeStops, error: rsError } = await supabase
            .from('route_stops').select('route_id').eq('stop_id', stopId)
        if (rsError) throw new Error(rsError.message)

        const routeIds = (routeStops || []).map((rs: any) => rs.route_id)
        if (routeIds.length === 0) return []

        let query = supabase.from('bus_schedules')
            .select('*')
            .in('route_id', routeIds)
            .order('departure_time', { ascending: true })

        if (onlyPublished) query = query.eq('is_published', true)
        const { data, error } = await query
        if (error) throw new Error(error.message)
        return (data || []).map(fromDbScheduleType)
    },

    async createSchedule(scheduleData: any) {
        const payload = scheduleData.schedule_type
            ? { ...scheduleData, schedule_type: toDbScheduleType(scheduleData.schedule_type) }
            : scheduleData
        const { data, error } = await supabase.from('bus_schedules').insert([payload]).select().single()
        if (error) throw new Error(error.message)
        return fromDbScheduleType(data)
    },

    /** Batch-creates several schedule rows in a single round-trip (e.g. one row per selected day-type) */
    async createSchedules(scheduleDataList: any[]) {
        const payloads = scheduleDataList.map(scheduleData =>
            scheduleData.schedule_type
                ? { ...scheduleData, schedule_type: toDbScheduleType(scheduleData.schedule_type) }
                : scheduleData
        )
        const { data, error } = await supabase.from('bus_schedules').insert(payloads).select()
        if (error) throw new Error(error.message)
        return (data || []).map(fromDbScheduleType)
    },

    async updateSchedule(scheduleId: string, updateData: any) {
        const payload = updateData.schedule_type
            ? { ...updateData, schedule_type: toDbScheduleType(updateData.schedule_type) }
            : updateData
        const { data, error } = await supabase.from('bus_schedules').update(payload).eq('id', scheduleId).select().single()
        if (error) throw new Error(error.message)
        return fromDbScheduleType(data)
    },

    async deleteSchedule(scheduleId: string) {
        const { error } = await supabase.from('bus_schedules').delete().eq('id', scheduleId)
        if (error) throw new Error(error.message)
    }
};
