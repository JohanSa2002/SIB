/** analyticsService — stub. Analytics via Supabase can be implemented in v3 */
export const analyticsService = {
    logEvent(_event: { event_name: string; properties?: Record<string, any> }) {
        // no-op
    },
    async getDashboardStats() {
        return null
    }
}
