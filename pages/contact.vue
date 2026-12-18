<template>
  <div>
    <HeroContact />
    <ContactVide />
  </div>
</template>

<script>
import HeroContact from '~/components/HeroContact.vue'
import { buildSeoHead } from '~/utils/seo'

export default {
  name: 'Contact',
  components: {
    HeroContact
  },
  head () {
    return buildSeoHead({
      title: 'Contactez-nous',
      description: 'Contactez l\'Association des Femmes Chercheures et Enseignantes Chercheures de Côte d\'Ivoire (AFEMC-CI) pour toute information sur nos activités, projets et adhésions.',
      path: '/contact'
    })
  }
}
</script>

<style scoped>

@media (forced-colors: active) {
  /* styles pour le mode forced-colors */
  .info-container {
    background-color: ButtonFace;
    color: ButtonText;
  }
  .form-container {
    background-color: ButtonFace;
    color: ButtonText;
  }
}
</style>
