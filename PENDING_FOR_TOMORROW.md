# Plan de Trabajo - SIBU (Continuación)

## 🎯 Avances de Hoy (2026-01-28)
*   **Estabilidad del Inicio:** Se solucionó el bloqueo de la "Loading Screen" con un timeout de seguridad y correcciones de enrutamiento/roles.
*   **Refactorización Completa del Panel de Promotor:**
    *   Nuevo diseño de cabecera centrado y moderno.
    *   Contadores de estadísticas dinámicos en la barra de acciones.
    *   **Subida de Imágenes Real:** Implementado soporte para subir fotos de negocios desde el dispositivo (sustituyendo URLs).
    *   Alineación de tablas corregida (headers y celdas centradas).
    *   Categorías actualizadas: "Área Turística" y "Viajes de Turismo".
*   **Gestión de Versiones:** Commit y Tag `promos-admin` creados y pusheados a GitHub.

## 🔜 Pendiente para Mañana
1.  **Visualización en Mapa:** Hacer que los negocios con promociones activas aparezcan como pines especiales o destacados en el mapa principal.
2.  **Dashboard del Conductor:** 
    *   Verificar la transmisión de ubicación en tiempo real (Telemetry).
    *   Asegurar que el estado "In Service" sea persistente y visible para los usuarios.
3.  **Sistema de Notificaciones:** Implementar avisos cuando un transporte favorito esté cerca (Punto 4 original).
4.  **Admin Verification:** Mejorar la visualización de documentos en el panel de administración para agilizar validaciones.

## 🛠️ Notas Técnicas
*   Las imágenes de negocios se guardan en `backend/uploads/businesses/`.
*   El frontend usa la constante `API_URL` de `apiClient.ts` para resolver las rutas de imágenes.
*   Se configuró el `.gitignore` para no subir archivos de la carpeta `uploads`.
