<template>
  <div class="card border-0 shadow-sm">
    <div class="card-header bg-white d-flex justify-content-between align-items-center py-3">
      <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
        <i class="bi bi-images me-2" style="color: #FB0683;" />
        Bannière d’accueil (Hero Slider)
      </h2>
      <button class="btn btn-sm btn-outline-primary" @click="addSlide">
        + Ajouter une image
      </button>
    </div>
    <div class="card-body">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <div class="mb-3">
        <label class="form-label fw-semibold">Titre affiché sur la bannière</label>
        <div class="input-group">
          <input v-model="heroTitle" type="text" class="form-control" placeholder="AFEMC-CI">
          <button class="btn text-white" style="background-color: #02063F;" :disabled="savingTitle" @click="saveTitle">
            {{ savingTitle ? 'Enregistrement...' : 'Enregistrer le titre' }}
          </button>
        </div>
      </div>

      <div v-if="loading" class="text-center py-3 text-muted">
        Chargement des slides...
      </div>

      <div v-else class="row g-3">
        <div v-for="(slide, index) in slides" :key="slide.id || ('new-' + index)" class="col-md-4">
          <div class="border rounded p-2 h-100 bg-light">
            <img :src="slide.image_url" :alt="slide.alt" class="img-fluid rounded mb-2 slide-preview">
            <div class="mb-2">
              <label class="form-label small mb-1">Texte alternatif (SEO)</label>
              <input v-model="slide.alt" type="text" class="form-control form-control-sm">
            </div>
            <div class="mb-2">
              <label class="form-label small mb-1">Remplacer l’image</label>
              <input type="file" accept="image/*" class="form-control form-control-sm" @change="onFileSelect($event, index)">
            </div>
            <div class="d-flex gap-2">
              <button class="btn btn-sm btn-success flex-grow-1" :disabled="slide._saving" @click="saveSlide(index)">
                {{ slide._saving ? '...' : 'Sauvegarder' }}
              </button>
              <button class="btn btn-sm btn-outline-danger" :disabled="slide._saving" @click="deleteSlide(index)">
                <i class="bi bi-trash" />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import herosliderData from '~/assets/data/herosliderData'

export default {
  name: 'AdminHeroSlider',
  data () {
    return {
      loading: true,
      savingTitle: false,
      heroTitle: herosliderData.title || 'AFEMC-CI',
      slides: [],
      status: { type: 'success', message: '' }
    }
  },
  async mounted () {
    await this.loadData()
  },
  methods: {
    setStatus (type, message) {
      this.status = { type, message }
    },
    async loadData () {
      this.loading = true
      try {
        if (this.$supabase && this.$supabase.isConfigured) {
          const hero = await this.$supabase.getSection('hero')
          if (hero && hero.title) {
            this.heroTitle = hero.title
          }
          const rows = await this.$supabase.select('hero_slides', 'select=*&order=sort_order.asc,created_at.asc')
          if (rows && rows.length > 0) {
            this.slides = rows.map(r => Object.assign({}, r, { _file: null, _saving: false }))
            return
          }
        }
      } catch (err) {
        this.setStatus('warning', 'Impossible de charger les slides depuis Supabase : ' + err.message)
      } finally {
        this.loading = false
      }
      this.slides = herosliderData.slides.map((s, idx) => ({
        id: null,
        image_url: s.image,
        alt: s.alt,
        sort_order: idx + 1,
        _file: null,
        _saving: false
      }))
    },
    async saveTitle () {
      this.savingTitle = true
      this.setStatus('info', '')
      try {
        await this.$supabase.saveSection('hero', { title: this.heroTitle })
        this.setStatus('success', 'Titre de la bannière enregistré.')
      } catch (err) {
        this.setStatus('danger', err.message)
      } finally {
        this.savingTitle = false
      }
    },
    addSlide () {
      this.slides.push({
        id: null,
        image_url: '/images/hero_bg.jpg',
        alt: 'Nouvelle image AFEMC-CI',
        sort_order: this.slides.length + 1,
        _file: null,
        _saving: false
      })
    },
    onFileSelect (event, index) {
      const file = event.target.files[0]
      if (!file) { return }
      this.$set(this.slides[index], '_file', file)
      this.$set(this.slides[index], 'image_url', URL.createObjectURL(file))
    },
    async saveSlide (index) {
      const slide = this.slides[index]
      this.$set(slide, '_saving', true)
      try {
        let imageUrl = slide.image_url
        if (slide._file) {
          imageUrl = await this.$supabase.uploadImage(slide._file, 'hero')
        }
        const payload = {
          image_url: imageUrl,
          alt: slide.alt || 'AFEMC-CI',
          sort_order: index + 1
        }
        if (slide.id) {
          await this.$supabase.update('hero_slides', 'id=eq.' + slide.id, payload)
        } else {
          const inserted = await this.$supabase.insert('hero_slides', payload)
          if (inserted && inserted[0]) {
            this.$set(slide, 'id', inserted[0].id)
          }
        }
        this.$set(slide, 'image_url', imageUrl)
        this.$set(slide, '_file', null)
        this.setStatus('success', 'Slide #' + (index + 1) + ' enregistré.')
      } catch (err) {
        this.setStatus('danger', err.message)
      } finally {
        this.$set(slide, '_saving', false)
      }
    },
    async deleteSlide (index) {
      const slide = this.slides[index]
      if (!confirm('Supprimer ce slide ?')) { return }
      if (!slide.id) {
        this.slides.splice(index, 1)
        return
      }
      this.$set(slide, '_saving', true)
      try {
        await this.$supabase.remove('hero_slides', 'id=eq.' + slide.id)
        this.slides.splice(index, 1)
        this.setStatus('success', 'Slide supprimé.')
      } catch (err) {
        this.setStatus('danger', err.message)
        this.$set(slide, '_saving', false)
      }
    }
  }
}
</script>

<style scoped>
.slide-preview {
  height: 150px;
  width: 100%;
  object-fit: cover;
}
</style>
