<!--
  TODO (ticket F1/F2): correo/WhatsApp son placeholders — confirmar canal real de soporte
  antes de publicar.
-->
<template>
  <LegalLayout title="Contacto">
    <h2>Soporte para pasajeros</h2>
    <p>
      ¿Tienes una duda, encontraste un error o quieres reportar una parada o bus?
      Escríbenos a <a href="mailto:soporte@sibpanama.com">soporte@sibpanama.com</a>.
    </p>

    <h2>¿Eres transportista o negocio local?</h2>
    <p>
      Si operas una ruta de transporte, un shuttle turístico o un negocio en Chiriquí y
      quieres aparecer en SIB, escríbenos a
      <a href="mailto:alianzas@sibpanama.com">alianzas@sibpanama.com</a> contándonos sobre tu
      negocio.
    </p>

    <h2>Otros enlaces</h2>
    <ul>
      <li><router-link to="/privacy-policy">Política de Privacidad</router-link></li>
      <li><router-link to="/terms">Términos de Servicio</router-link></li>
    </ul>
  </LegalLayout>
</template>

<script setup lang="ts">
import LegalLayout from '@/components/legal/LegalLayout.vue'
</script>
