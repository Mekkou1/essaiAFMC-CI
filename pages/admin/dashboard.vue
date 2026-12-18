<template>
  <div>
    <div class="page-banner py-4 text-white text-center">
      <div class="container">
        <h1 class="h3 fw-bold mb-1">
          Tableau de bord — Page d’accueil
        </h1>
        <p class="mb-0 small opacity-75">
          Toutes vos modifications enregistrées ici sont immédiatement publiées sur www.afemc-ci.com
        </p>
      </div>
    </div>

    <div class="container mt-4">
      <div class="row g-3 mb-4">
        <div v-for="link in quickLinks" :key="link.to" class="col-6 col-md-4 col-lg-2">
          <NuxtLink :to="link.to" class="card h-100 text-decoration-none shadow-sm border-0 quick-card">
            <div class="card-body text-center py-3">
              <i :class="link.icon" class="fs-4 mb-1 d-block" style="color: #FB0683;" />
              <span class="small fw-semibold" style="color: #02063F;">{{ link.label }}</span>
            </div>
          </NuxtLink>
        </div>
      </div>

      <HeroSlider class="mb-4" />
      <AboutSection class="mb-4" />
      <NosObjectifs class="mb-4" />
      <NewsVideo class="mb-4" />
    </div>
  </div>
</template>

<script>
import HeroSlider from '~/components/admin/HeroSlider.vue'
import AboutSection from '~/components/admin/AboutSection.vue'
import NosObjectifs from '~/components/admin/NosObjectifs.vue'
import NewsVideo from '~/components/admin/NewsVideo.vue'

export default {
  name: 'AdminDashboardPage',
  components: {
    HeroSlider,
    AboutSection,
    NosObjectifs,
    NewsVideo
  },
  layout: 'admin',
  data () {
    const base = (this.$config && this.$config.adminBase) || '/espace-gestion-afemc'
    return {
      quickLinks: [
        { to: `${base}/about`, label: 'Présentation', icon: 'bi bi-info-circle' },
        { to: `${base}/organigramme`, label: 'Organigramme', icon: 'bi bi-people' },
        { to: `${base}/structure`, label: 'Structure', icon: 'bi bi-diagram-3' },
        { to: `${base}/phototheque`, label: 'Photothèque', icon: 'bi bi-images' },
        { to: `${base}/videotheque`, label: 'Vidéothèque', icon: 'bi bi-play-btn' },
        { to: `${base}/contact`, label: 'Contact', icon: 'bi bi-envelope' }
      ]
    }
  },
  head () {
    return {
      title: 'Tableau de bord Admin - AFEMC-CI'
    }
  }
}
</script>

<style scoped>
.page-banner {
  background-color: #02063F;
}
.quick-card {
  transition: transform 0.15s ease, box-shadow 0.15s ease;
}
.quick-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 0.5rem 1rem rgba(2, 6, 63, 0.12) !important;
}
</style>
