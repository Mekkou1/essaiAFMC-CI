<template>
  <div>
    <div class="page-banner py-4 text-white text-center">
      <div class="container">
        <h1 class="h3 fw-bold mb-0">
          Gestion de la Présentation &amp; des Missions
        </h1>
      </div>
    </div>
    <div class="container mt-4">
      <PresentationVue class="mb-4" />
      <MissionVue class="mb-4" />
    </div>
  </div>
</template>

<script>
import PresentationVue from '~/components/admin/PresentationVue.vue'
import MissionVue from '~/components/admin/MissionVue.vue'

export default {
  name: 'AdminAboutPage',
  components: {
    PresentationVue,
    MissionVue
  },
  layout: 'admin',
  head () {
    return {
      title: 'Admin Présentation - AFEMC-CI'
    }
  }
}
</script>

<style scoped>
.page-banner {
  background-color: #02063F;
}
</style>
