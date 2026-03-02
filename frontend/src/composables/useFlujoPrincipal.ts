import { ref } from 'vue'
import { useMapState } from './useMapState'
import { useDirectionsRoute } from './useDirectionsRoute'
import { useParadaCercana } from './useParadaCercana'
import type { BusStop } from '@/types'
import { useRouteStore } from '@/stores/route'

export const useFlujoPrincipal = () => {
    const { limpiarMapa } = useMapState()
    const paradaCercanaInst = useParadaCercana()
    const { encontrarParadaCercana, paradaCercana } = paradaCercanaInst
    const { trazarRuta } = useDirectionsRoute()
    const cargando = ref(false)
    const errorMsg = ref('')

    // Simulated obtenerUbicacion (since it was just navigator.geolocation)
    const obtenerUbicacion = (): Promise<{ lat: number, lng: number }> => {
        return new Promise((resolve, reject) => {
            if (!navigator.geolocation) return reject(new Error('No geolocation'))
            navigator.geolocation.getCurrentPosition(
                (pos) => resolve({ lat: pos.coords.latitude, lng: pos.coords.longitude }),
                (err) => reject(err),
                { enableHighAccuracy: true, timeout: 8000, maximumAge: 30000 }
            )
        })
    }

    const procesarSeleccionDeRuta = async (
        _ruta: { id: string },
        paradas: BusStop[],
        map: google.maps.Map | undefined,
        addCleanMarker: Function,
        skipGuidedZoom = false,
        onStopClick?: (stop: BusStop) => void
    ) => {
        if (!map) return

        try {
            // ── PASO 1: Limpiar todo lo que había antes ──────────
            limpiarMapa()
            cargando.value = true

            // ── PASO 2: Obtener ubicación ──
            let ubicacion: { lat: number, lng: number } | null = null;
            try {
                ubicacion = await obtenerUbicacion();
            } catch (err) {
                console.warn('SIBU | No se pudo obtener ubicación', err);
            }

            const paradasFormateadas = paradas.map((p, i) => ({
                id: typeof p.id === 'string' ? parseInt(p.id) || i : p.id || i,
                nombre: p.name,
                latitud: p.latitude,
                longitud: p.longitude,
                orden: i
            }));

            if (paradasFormateadas.length < 2) return;

            if (!ubicacion) {
                await trazarRuta(paradasFormateadas, map, false);
                return;
            }

            // ── PASO 3: Dibujar ruta completa (fondo, gris tenue) ─
            await trazarRuta(paradasFormateadas, map, true);

            // ── PASO 4: Calcular parada más cercana (Omitir si skipGuidedZoom) ───────────────
            if (skipGuidedZoom) {
                const bounds = new google.maps.LatLngBounds()
                paradasFormateadas.forEach(p => bounds.extend(new google.maps.LatLng(p.latitud, p.longitud)))
                map.fitBounds(bounds, { top: 100, bottom: 100, left: 60, right: 60 })
                return;
            }

            await encontrarParadaCercana(ubicacion, paradas, map)
            const paradaCercanaFound = paradaCercana.value
            if (!paradaCercanaFound) return;

            const routeStore = useRouteStore()
            if (routeStore.selectedRouteId !== _ruta.id) return;

            // ── PASO 5: Dibujar tramo relevante (Amarillo Vivo) ───────
            const idx = paradasFormateadas.findIndex(p => {
                const samePos = Math.abs(p.longitud - paradaCercanaFound.longitude) < 0.0001 &&
                    Math.abs(p.latitud - paradaCercanaFound.latitude) < 0.0001;
                return samePos || p.nombre === paradaCercanaFound.name;
            });

            if (idx !== -1) {
                const tramoRelevante = paradasFormateadas.slice(idx)
                if (tramoRelevante.length > 1) {
                    await trazarRuta(tramoRelevante, map, false)
                }
            }

            // ── PASO 6: Dibujar marcadores de todas las paradas ──────────
            paradasFormateadas.forEach((p, i) => {
                const esCercana = i === idx;
                const esPasada = idx !== -1 && i < idx;

                addCleanMarker(
                    { lat: p.latitud, lng: p.longitud },
                    p.nombre,
                    esCercana ? 'cercana' : (esPasada ? 'pasada' : 'normal'),
                    () => {
                        if (onStopClick && paradas[i]) {
                            onStopClick(paradas[i]);
                        }
                    }
                );
            });

            // ── PASO 7: Zoom centrado en usuario + parada cercana ─
            hacerZoomAlTramoRelevante(ubicacion, paradaCercanaFound, map)

        } catch (error) {
            console.error('SIBU | Error procesando ruta:', error)
            errorMsg.value = 'No se pudo cargar la ruta'
        } finally {
            cargando.value = false
        }
    }

    // ZOOM QUE MUESTRA USUARIO Y PARADA CERCANA:
    const hacerZoomAlTramoRelevante = (
        ubicacion: { lat: number, lng: number },
        paradaCercana: BusStop,
        map: google.maps.Map
    ) => {
        const bounds = new google.maps.LatLngBounds()

        // Incluir solo estos dos puntos clave
        bounds.extend(new google.maps.LatLng(ubicacion.lat, ubicacion.lng))
        bounds.extend(
            new google.maps.LatLng(paradaCercana.latitude, paradaCercana.longitude)
        )

        // Ajustar zoom con padding generoso para que se vean bien
        map.fitBounds(bounds, {
            top: 100,     // espacio para la navbar
            bottom: 200,  // espacio para el bottom sheet de ETA
            left: 60,
            right: 60
        })

        // Asegurar zoom mínimo para que se vea el contexto de la calle
        google.maps.event.addListenerOnce(
            map,
            'bounds_changed',
            () => {
                if ((map.getZoom() ?? 0) > 17) {
                    map.setZoom(17) // no acercar demasiado
                }
                if ((map.getZoom() ?? 0) < 14) {
                    map.setZoom(14) // no alejar demasiado
                }
            }
        )
    }

    return { procesarSeleccionDeRuta, cargando, errorMsg }
}
