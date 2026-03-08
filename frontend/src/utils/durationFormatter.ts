/**
 * Formats a duration in minutes to a human-readable string.
 * It will always show minutes, even if it's more than 60, e.g., "70 min".
 */
export function formatDurationMinutes(minutes: number): string {
    const rounded = Math.round(minutes);
    return `${rounded}`;
}
