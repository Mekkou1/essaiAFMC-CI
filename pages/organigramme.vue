<template>
  <div>
    <!-- Hero Section -->
    <div>
      <HeroAbout />
      <h2 class="head-title">
        Organigramme
      </h2>
    </div>
    <div class="py-5 contener">
      <div class="row">
        <div class="col-md-12 text-center">
          <h2 class="main-heading" style="background-color: #2e2b6f;">
            MEMBRES FONDATEURS
          </h2>
        </div>
        <FonderMenbers />
      </div>
    </div>
    <div class="py-5 contener">
      <div class="row">
        <div class="col-md-12 text-center">
          <h2 class="main-heading" style="background-color: #FCCEC7;">
            Bureau Exécutif
          </h2>
        </div>
        <GouvernanceVue />
      </div>
    </div>
    <div class="py-5 contener">
      <div class="row">
        <div class="col-md-12 text-center">
          <h2 class="main-heading" style="background-color: #FEBCE0;">
            Conseillières
          </h2>
        </div>
        <ConseilliereVue />
      </div>
    </div>
    <div class="py-5 contener">
      <div class="row">
        <div class="col-md-12 text-center">
          <h2 class="main-heading" style="background-color: #FE6D03;">
            Sections
          </h2>
        </div>
        <SectionsVue />
      </div>
    </div>
    <div class="py-5 contener">
      <div class="row">
        <div class="col-md-12 text-center">
          <h2 class="main-heading" style="background-color: #FEBCE0;">
            COMMITE D'ORIENTATION ET SCIENTIFIQUE
          </h2>
        </div>
        <ComiteScientifique />
      </div>
    </div>
    <div class="py-5 contener">
      <div class="row">
        <div class="col-md-12 text-center">
          <h2 class="main-heading" style="background-color: #FF2F0F;">
            CELLULE GENRE
          </h2>
        </div>
        <CelluleGenre />
      </div>
    </div>
    <div class="py-5 contener">
      <div class="row">
        <div class="col-md-12 text-center">
          <h2 class="main-heading" style="background-color: #CCCCCC;">
            MEMBRES D'HONNEUR
          </h2>
        </div>
        <MembresHonneur />
      </div>
    </div>
    <div class="py-5 contener">
      <div class="row">
        <div class="col-md-12 text-center">
          <h2 class="main-heading" style="background-color: #E590E8;">
            PRESIDENTES HONORAIRES
          </h2>
        </div>
        <PresidentesHonoraires />
      </div>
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
  name: 'Organigramme',
  head () {
    return buildSeoHead({
      title: 'Organigramme',
      description: 'Découvrez la gouvernance de l\'AFEMC-CI : membres fondateurs, Bureau Exécutif, conseillères, sections, Comité d\'Orientation Scientifique, Cellule Genre et présidentes honoraires.',
      path: '/organigramme'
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
    width: 100%; /* Prendre toute la largeur du conteneur */
    text-align: center; /* Centrer le texte */
    margin: 0; /* Supprimer les marges par défaut */
    padding: 10px 0; /* Ajouter un peu d'espace autour du texte pour améliorer l'apparence */
    border-radius: 0; /* Assurer qu'il n'y a pas de bord arrondi */
}
</style>
