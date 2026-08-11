import imageCompression from 'browser-image-compression'

/**
 * Shared preset for all image uploads. Normalizes every source format
 * (JPEG, PNG, HEIC on Safari, etc.) to WebP so heavy phone photos
 * (HEIC/JPEG frequently land at 8-12MB) never hit Supabase Storage raw.
 * initialQuality is kept high since maxSizeMB is generous — most photos
 * won't need real quality loss to fit under the cap.
 */
export const WEBP_COMPRESSION_OPTIONS = {
    maxSizeMB: 2,
    maxWidthOrHeight: 1920,
    useWebWorker: true,
    fileType: 'image/webp' as const,
    initialQuality: 0.9,
}

/** Compresses/converts an image File to WebP. Falls back to the original file if compression fails. */
export async function compressToWebp(file: File): Promise<File> {
    try {
        return await imageCompression(file, WEBP_COMPRESSION_OPTIONS)
    } catch (err) {
        console.error('Error compressing image', err)
        return file
    }
}
