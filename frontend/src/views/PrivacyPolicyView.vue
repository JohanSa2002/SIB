<!--
  TODO (ticket F1): borrador funcional pendiente de revisión por asesoría legal antes de
  publicar en producción. El correo de contacto y los plazos de retención son placeholders
  — confirmar con el equipo antes de dar por cerrado el ticket.
-->
<template>
  <LegalLayout title="Política de Privacidad" updated="19 de agosto de 2026">
    <h2>1. Responsable del tratamiento</h2>
    <p>
      Esta Política de Privacidad aplica a SIB Panamá ("SIB", "nosotros"), la plataforma de
      movilidad y turismo disponible en <a href="https://sibpanama.com">sibpanama.com</a>.
      Para cualquier consulta sobre tus datos personales puedes escribirnos a
      <a href="mailto:privacidad@sibpanama.com">privacidad@sibpanama.com</a>.
    </p>

    <h2>2. Qué datos recopilamos</h2>
    <ul>
      <li><strong>Datos de cuenta:</strong> correo electrónico, nombre y rol (pasajero, transportista, promotor) al registrarte.</li>
      <li><strong>Geolocalización:</strong> tu ubicación, solo cuando activas la app o el navegador te lo autoriza, para mostrarte la parada más cercana y estimar tiempos de llegada.</li>
      <li><strong>Datos de uso:</strong> eventos de interacción con la app (por ejemplo, qué ruta consultas o qué botón presionas) para entender qué funciona y mejorar el servicio.</li>
      <li><strong>Favoritos y preferencias:</strong> rutas, paradas o negocios que guardas dentro de la app.</li>
    </ul>

    <h2>3. Con quién compartimos tus datos</h2>
    <p>
      Usamos proveedores externos como encargados del tratamiento, que procesan datos en
      nuestro nombre bajo sus propias políticas de seguridad:
    </p>
    <ul>
      <li><strong>Supabase</strong> — aloja nuestra base de datos y gestiona la autenticación de cuentas.</li>
      <li><strong>Google Maps Platform</strong> — procesa la geolocalización y calcula rutas/tiempos cuando usas el mapa.</li>
    </ul>
    <p>No vendemos tus datos personales a terceros.</p>

    <h2>4. Para qué usamos tus datos</h2>
    <p>
      Para operar el servicio de rastreo de transporte, mostrarte paradas y rutas cercanas,
      permitirte guardar favoritos, y para medir el uso de la app y priorizar mejoras.
    </p>

    <h2>5. Cuánto tiempo conservamos tus datos</h2>
    <p>
      Los datos de tu cuenta se conservan mientras la mantengas activa. Los registros de uso
      (eventos de analítica) se conservan hasta 12 meses. Puedes solicitar la eliminación de
      tu cuenta y tus datos en cualquier momento escribiéndonos.
    </p>

    <h2>6. Tus derechos</h2>
    <p>
      Puedes solicitar acceso, corrección o eliminación de tus datos personales, así como
      retirar tu consentimiento para el uso de geolocalización desde los permisos de tu
      navegador o dispositivo en cualquier momento. Escríbenos a
      <a href="mailto:privacidad@sibpanama.com">privacidad@sibpanama.com</a> para ejercer
      estos derechos.
    </p>

    <h2>7. Menores de edad</h2>
    <p>
      SIB no está dirigido a menores de 13 años y no recopilamos intencionalmente datos de
      niños por debajo de esa edad.
    </p>

    <h2>8. Cambios a esta política</h2>
    <p>
      Podemos actualizar esta política ocasionalmente. Publicaremos cualquier cambio en esta
      misma página con su fecha de actualización.
    </p>
  </LegalLayout>
</template>

<script setup lang="ts">
import LegalLayout from '@/components/legal/LegalLayout.vue'
</script>
