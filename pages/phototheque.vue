<template>
  <div>
    <!-- Hero Section -->
    <div>
      <HeroActualite />
      <h2 class="head-title">
        Photothèque
      </h2>
    </div>

    <div class="py-5 contener" style="background-color: white;">
      <div class="row">
        <div class="col-md-12 text-center">
          <!-- Show ImageGallery if no specific photo section is selected -->
          <ImageGallery v-if="!selectedPhotoSection" @show-section="showSection" />

          <!-- Show the PhotoGallery component dynamically based on selection -->
          <PhotoGallery
            v-if="selectedPhotoSection"
            :title="selectedPhotoSection.title"
            :photos="selectedPhotoSection.photos"
            @go-back="goBack"
          />
        </div>
      </div>
    </div>
  </div>
</template>

<script>
// Importation des données externalisées
import { photoSections } from '@/assets/data/photothequeData'
import ImageGallery from '@/components/ImageGallery.vue'
import PhotoGallery from '@/components/PhotoGallery.vue'
import { buildSeoHead } from '~/utils/seo'

export default {
  name: 'PhotothequePage',
  components: {
    ImageGallery,
    PhotoGallery
  },
  data () {
    return {
      sectionsMap: Object.assign({}, photoSections),
      selectedPhotoSection: null // Gère la section affichée
    }
  },
  head () {
    return buildSeoHead({
      title: 'Photothèque',
      description: 'Galerie photos des événements, partenariats, journées scientifiques et cérémonies de l\'AFEMC-CI.',
      path: '/phototheque'
    })
  },
  async mounted () {
    if (!this.$supabase || !this.$supabase.isConfigured) { return }
    try {
      const [albums, photos] = await Promise.all([
        this.$supabase.select('photo_albums', 'select=*&order=sort_order.asc,created_at.asc'),
        this.$supabase.select('photos', 'select=*&order=sort_order.asc,created_at.asc')
      ])
      if (albums && albums.length > 0) {
        const nextMap = {}
        albums.forEach((a) => {
          nextMap[a.slug] = {
            title: a.title,
            photos: (photos || [])
              .filter(p => p.album_slug === a.slug)
              .map(p => p.image_url)
          }
        })
        this.sectionsMap = nextMap
      }
    } catch (e) {
      // fallback local
    }
  },
  methods: {
    showSection (slug) {
      // Définir la section de photos sélectionnée à partir du slug
      this.selectedPhotoSection = this.sectionsMap[slug] || null
    },
    goBack () {
      // Réinitialiser pour afficher à nouveau la galerie d'images principale
      this.selectedPhotoSection = null
    }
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
</style>
