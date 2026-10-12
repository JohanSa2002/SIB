# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SIBU / "SIB Panamá" is a public-transport and tourism app for Panama: a Vue 3 + Vite + TypeScript + Tailwind CSS SPA in `frontend/`, managed with `bun`, and packaged for Android with Capacitor (`frontend/android/`, appId `com.sibu.app`).

**There is no custom backend.** The FastAPI/Python backend was removed in commit `84055a2` ("migrate fully to Supabase"). All data, auth and storage go straight from the browser to **Supabase** through `@supabase/supabase-js`. Some files still describe the old backend and are out of date: the backend targets in the `Makefile`, `README.md`, `.cursor/rules/main.mdc`, `.gitea/workflows/quality_assurance.yaml` and `VITE_API_URL` in `.env.example`. Don't follow them, and don't recreate `backend/` unless asked.

## Commands

Run these from `frontend/`:
```bash
bun install
bun run dev            # http://localhost:5173
bun run build          # vite build only, no type-check
bun run preview
bunx vue-tsc --noEmit -p tsconfig.app.json   # type-check (vue-tsc is installed, but no script runs it)
```
From the repo root, `make dev-frontend`, `make install-frontend` and `make build-frontend` still work. The other targets (`dev`, `migrate-*`, `seed`, `db-*`, `import-coordinates`, `*-backend`) point at the deleted backend.

There is no test runner, linter or formatter set up (no `test`, `lint` or `format` scripts in `package.json`).

**Package management:** NEVER edit `package.json` by hand; use `bun add <package>`.

## Environment Variables (`frontend/.env.development`, `.env.production`)
```
VITE_SUPABASE_URL=...
VITE_SUPABASE_ANON_KEY=...
VITE_GOOGLE_MAPS_API_KEY=...
```
`src/supabase.ts` logs an error (and `alert`s in dev) when the Supabase vars are missing.

## Database (Supabase)

- `supabase_schema.sql` (repo root) is the base schema; `supabase/migrations/*.sql` holds the later incremental changes (date-prefixed `YYYYMMDD_name.sql`). Add schema changes as a new file there.
- Access control is done with Supabase RLS policies, not app code, so a new table or query usually needs a matching policy.
- `src/types/supabase.ts` is empty. Generated types are not wired in, and shared types live in `src/types/index.ts`.

## Frontend Architecture

**Data flow:** views/components → Pinia stores (`src/stores/`, one per domain) → services (`src/services/`, one per resource) → Supabase client (`src/supabase.ts`). Services call Supabase directly. `telemetryService` is a no-op stub; live driver GPS tracking isn't built yet, and no Supabase Realtime channels are in use.

**Auth** (`src/supabase.ts` and `src/stores/auth.ts`):
- The Supabase client uses a hybrid storage adapter. Sessions go to `localStorage` by default, or stay in `sessionStorage` when one is already there (the non-persistent "remember me off" case).
- `useAuthStore` listens to `onAuthStateChange` and reloads the user profile only on `SIGNED_IN` and `INITIAL_SESSION`, never on `TOKEN_REFRESHED`. Reloading on token refresh caused network hangs when a phone woke from sleep.
- User roles are `PASSENGER` (default), `DRIVER`, `PROMOTER` and `ADMIN`.

**Router** (`src/router/index.ts`): `meta.requiresAuth` plus `meta.role`, where `role` is a single role or an array, e.g. `['DRIVER', 'ADMIN']`. The `beforeEach` guard races `supabase.auth.getSession()` against a 3-second timeout so the UI never blocks. Per-route SEO tags live in `router/seoMeta.ts`.

**State persistence:** `pinia-plugin-persistedstate` is registered in `main.ts`, but only stores that opt in with `persist` are saved: `auth`, `coupon`, `map`, `route`, `shuttle` and `taxi`.

**Maps:** the Google Maps logic lives in composables: `useGoogleMaps`, `useMapState`, `useDirectionsRoute`, `useETA`, `useParadaCercana` and `useFlujoPrincipal`, which drives the main map flow. Map UI pieces are in `components/map/`.

**PWA / caching** (`vite.config.ts`): `vite-plugin-pwa` is configured with `selfDestroying: true`, so the service worker is currently being unregistered and is effectively off. If it is re-enabled, the Workbox config is already in place. It uses StaleWhileRevalidate for Supabase `routes`, `bus_stops` and `businesses`, NetworkFirst for the rest of `/rest/v1`, CacheFirst for Storage images and Maps, and denies `/api` and `/rest/v1` as navigation fallbacks to prevent blank screens.

**i18n:** `vue-i18n` with `es` (primary) and `en` in `src/i18n/locales/`. User-facing strings and code comments are mostly in Spanish.

## Deployment

- The web build (`bun install && bun run build` → `dist/`) is deployed through Nixpacks (`frontend/nixpacks.toml`) and Coolify, triggered by `.gitea/workflows/deploy.yaml` on every push to `main`. `frontend/vercel.json` adds an SPA rewrite for Vercel.
- Android: `bun run build`, then `bunx cap sync android`. Capacitor serves `dist/`.

## Conventions
- Always use `<script setup lang="ts">`, and the `@/` alias for `src/`.
- `components/` holds reusable pieces (grouped into `admin/`, `auth/`, `common/`, `layouts/`, `map/` and `transporte/`); `views/` holds full screens. Admin screens are `views/Admin*.vue`.
