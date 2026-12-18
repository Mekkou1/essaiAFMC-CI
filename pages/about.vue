<template>
  <div>
    <!-- Hero Section -->
    <div>
      <HeroAbout />
      <h2 class="head-title">
        Présentation
      </h2>
    </div>

    <PresentationVue />
    <div class="py-5 contener">
      <div class="row missions">
        <div class="col-md-12 text-center">
          <h2 class="main-heading">
            Missions
          </h2>
        </div>
        <MissionVue />
      </div>
      <!-- Objectives Section -->
      <NosObjectifs />
      <!-- Ressources Section -->
      <RessourcesVue />
    </div>
    <div class="py-5 contener" style="background-color: white;">
      <div class="row">
        <div class="col-md-12 text-center">
          <SliderVue />
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { buildSeoHead } from '~/utils/seo'

export default {
  name: 'About',
  head () {
    return buildSeoHead({
      title: 'Présentation',
      description: 'Découvrez l\'histoire, les missions, les objectifs et les ressources de l\'Association des Femmes Chercheures et Enseignantes Chercheures de Côte d\'Ivoire (AFEMC-CI), fondée le 14 janvier 1995.',
      path: '/about'
    })
  }
}
</script>

<style scoped>
.head-title {
    background-color: #02063F;
    font-size: 25px;
    font-weight: bold;
    font-style: italic;
    width: 100%;
    text-align: center;
    margin: 0;
    padding: 10px 0;
    border-radius: 0;
}

.contener {
  overflow-x: hidden; /* Évite le défilement horizontal */
}

/* Styles supplémentaires pour assurer une mise en page fluide */
@media (max-width: 768px) {
  .head-title {
    font-size: 20px; /* Ajuste la taille de police pour les petits écrans */
  }
}
</style>
