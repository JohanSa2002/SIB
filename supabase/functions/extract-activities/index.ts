// Edge Function: extrae actividades/eventos de una página web con AgentQL.
// La API key vive solo aquí, como secreto AGENTQL_API_KEY. Solo la puede usar un ADMIN.
// No escribe en la base de datos: devuelve los datos para que el admin los revise.
import { createClient } from 'npm:@supabase/supabase-js@2'

const AGENTQL_ENDPOINT = 'https://api.agentql.com/v1/query-data'
const AGENTQL_TIMEOUT_MS = 90_000

// Las descripciones entre paréntesis deben ir en una sola línea
const ACTIVITIES_QUERY = `
{
    activities(Eventos, tours o actividades turísticas que se ofrecen en la página)[] {
        name(Título del evento o actividad)
        description(Descripción tal como aparece en la página)
        start_date(Fecha de inicio en formato YYYY-MM-DD)
        end_date(Fecha de fin en formato YYYY-MM-DD)
        start_time(Hora de inicio en formato HH:MM de 24 horas)
        end_time(Hora de fin en formato HH:MM de 24 horas)
        location(Lugar o dirección donde se realiza)
        organizer(Empresa u organizador)
        image_url(URL de la imagen principal)
        link(URL con más información)
    }
}
`

const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
}

function json(body: unknown, status = 200) {
    return new Response(JSON.stringify(body), {
        status,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
}

function toText(value: unknown): string | null {
    if (typeof value !== 'string') return null
    return value.trim() || null
}

function toDate(value: unknown): string | null {
    const text = toText(value)
    if (!text || !/^\d{4}-\d{2}-\d{2}$/.test(text)) return null
    const date = new Date(`${text}T00:00:00Z`)
    // Descarta fechas imposibles como 2026-02-31
    return !Number.isNaN(date.getTime()) && date.toISOString().startsWith(text) ? text : null
}

function toTime(value: unknown): string | null {
    const match = toText(value)?.match(/^([01]?\d|2[0-3]):([0-5]\d)(:[0-5]\d)?$/)
    return match ? `${match[1]!.padStart(2, '0')}:${match[2]}` : null
}

function parseHttpUrl(value: unknown, base?: string): string | null {
    const text = toText(value)
    if (!text) return null
    try {
        const url = new URL(text, base)
        return url.protocol === 'http:' || url.protocol === 'https:' ? url.href : null
    } catch {
        return null
    }
}

Deno.serve(async (req) => {
    if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders })
    if (req.method !== 'POST') return json({ error: 'Método no permitido' }, 405)

    // 1. Solo administradores: cada extracción consume créditos de AgentQL
    const supabase = createClient(
        Deno.env.get('SUPABASE_URL')!,
        Deno.env.get('SUPABASE_ANON_KEY')!,
        { global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } } },
    )
    const { data: isAdmin, error: roleError } = await supabase.rpc('is_admin')
    if (roleError) {
        console.error('Error verificando rol:', roleError.message)
        return json({ error: 'No se pudo verificar tu sesión' }, 401)
    }
    if (isAdmin !== true) return json({ error: 'Solo un administrador puede importar' }, 403)

    // 2. Validar entrada
    const body = await req.json().catch(() => null)
    const pageUrl = parseHttpUrl(body?.url)
    if (!pageUrl) return json({ error: 'Escribe una URL válida (http o https)' }, 400)

    const apiKey = Deno.env.get('AGENTQL_API_KEY')
    if (!apiKey) return json({ error: 'Falta configurar el secreto AGENTQL_API_KEY en Supabase' }, 500)

    // 3. Consultar AgentQL
    let response: Response
    try {
        response = await fetch(AGENTQL_ENDPOINT, {
            method: 'POST',
            headers: { 'X-API-Key': apiKey, 'Content-Type': 'application/json' },
            body: JSON.stringify({
                url: pageUrl,
                query: ACTIVITIES_QUERY,
                params: { wait_for: 3, is_scroll_to_bottom_enabled: true, mode: 'fast' },
            }),
            signal: AbortSignal.timeout(AGENTQL_TIMEOUT_MS),
        })
    } catch (error) {
        console.error('AgentQL no respondió:', error)
        return json({ error: 'AgentQL tardó demasiado o no respondió. Intenta de nuevo.' }, 504)
    }

    if (!response.ok) {
        console.error('AgentQL error', response.status, await response.text())
        const message = response.status === 401 || response.status === 403
            ? 'AgentQL rechazó la API key'
            : response.status === 429
                ? 'Se alcanzó el límite de uso de AgentQL'
                : `AgentQL devolvió un error (${response.status})`
        return json({ error: message }, 502)
    }

    // 4. Limpiar la respuesta: lo extraído de una web no es confiable
    const result = await response.json().catch(() => null)
    const items: Record<string, unknown>[] = Array.isArray(result?.data?.activities) ? result.data.activities : []

    const activities = items
        .map((item) => ({
            name: toText(item?.name),
            description: toText(item?.description),
            start_date: toDate(item?.start_date),
            end_date: toDate(item?.end_date),
            start_time: toTime(item?.start_time),
            end_time: toTime(item?.end_time),
            location: toText(item?.location),
            organizer: toText(item?.organizer),
            image_url: parseHttpUrl(item?.image_url, pageUrl),
            link: parseHttpUrl(item?.link, pageUrl) ?? pageUrl,
        }))
        .filter((activity) => activity.name)

    return json({ activities })
})
