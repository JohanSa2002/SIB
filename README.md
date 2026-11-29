# SIBU / SIB Panamá

Aplicación de transporte público y turismo para Panamá: rutas, paradas, horarios, taxis, viajes turísticos, actividades y cupones. Funciona en la web y en Android.

## Tecnología

- **Frontend:** Vue 3, Vite, TypeScript, Tailwind CSS, Pinia y Vue Router
- **Backend:** Supabase (base de datos, autenticación, archivos y Edge Functions). No hay servidor propio.
- **Mapas:** Google Maps
- **Móvil:** Capacitor (Android)
- **Paquetes:** Bun

## Estructura

```
frontend/              Aplicación web y proyecto Android
supabase/migrations/   Cambios de la base de datos
supabase/functions/    Edge Functions
```

## Primeros pasos

Necesitas [Bun](https://bun.sh).

```bash
cd frontend
bun install
bun run dev        # http://localhost:5173
```

Copia `frontend/.env.example` a `frontend/.env.development` y completa los valores:

```
VITE_SUPABASE_URL=
VITE_SUPABASE_ANON_KEY=
VITE_GOOGLE_MAPS_API_KEY=
```

Todo lo que empieza por `VITE_` queda visible en el navegador: nunca pongas ahí claves privadas.

## Comandos

| Comando (desde la raíz) | Qué hace |
|---|---|
| `make install` | Instala dependencias |
| `make dev` | Servidor de desarrollo |
| `make check` | Revisa los tipos |
| `make build` | Compila para producción |
| `make android` | Compila y sincroniza Android |

## Base de datos

Cada cambio es un archivo nuevo en `supabase/migrations/` llamado `AAAAMMDDHHMMSS_nombre.sql`.

```bash
supabase db push --remote=<ref-del-proyecto> --dry-run   # revisar
supabase db push --remote=<ref-del-proyecto>             # aplicar
```

`supabase_schema.sql` es el esquema inicial y se conserva solo como referencia histórica.

## Roles

`PASSENGER` (por defecto), `DRIVER`, `PROMOTER` y `ADMIN`. El registro siempre crea un pasajero. Los demás roles los asigna un admin; las cuentas `ADMIN` solo se pueden crear desde el panel de Supabase.

## Importar actividades

El panel de admin tiene la opción **Importar**, que extrae eventos de una página web con [AgentQL](https://docs.agentql.com). La función necesita el secreto `AGENTQL_API_KEY` en Supabase:

```bash
supabase secrets set --env-file supabase/functions/.env --remote=<ref-del-proyecto>
supabase functions deploy extract-activities --remote=<ref-del-proyecto> --use-api
```

## Publicación

Cada push a `main` publica la web en Vercel.
