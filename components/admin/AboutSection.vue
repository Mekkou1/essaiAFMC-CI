<template>
  <div class="card border-0 shadow-sm">
    <div class="card-header bg-white py-3">
      <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
        <i class="bi bi-card-text me-2" style="color: #FB0683;" />
        Section « Qui sommes-nous ? »
      </h2>
    </div>
    <div class="card-body">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <form @submit.prevent="save">
        <div class="mb-3">
          <label class="form-label fw-semibold">Texte de présentation</label>
          <textarea v-model="form.text" class="form-control" rows="4" required />
        </div>

        <div class="row g-3 mb-3">
          <div class="col-md-6">
            <label class="form-label fw-semibold">Image 1 (haut / milieu)</label>
            <img :src="form.photoMiddle" alt="Aperçu image 1" class="img-thumbnail d-block mb-2 preview-img">
            <input type="file" accept="image/*" class="form-control form-control-sm" @change="onFileSelect($event, 'middle')">
          </div>
          <div class="col-md-6">
            <label class="form-label fw-semibold">Image 2 (bas)</label>
            <img :src="form.photoBottom" alt="Aperçu image 2" class="img-thumbnail d-block mb-2 preview-img">
            <input type="file" accept="image/*" class="form-control form-control-sm" @change="onFileSelect($event, 'bottom')">
          </div>
        </div>

        <button type="submit" class="btn text-white fw-semibold" style="background-color: #FB0683;" :disabled="saving">
          {{ saving ? 'Enregistrement...' : 'Enregistrer la section' }}
        </button>
      </form>
    </div>
  </div>
</template>

<script>
import aboutsectionData from '~/assets/data/aboutsectionData'

export default {
  name: 'AdminAboutSection',
  data () {
    return {
      saving: false,
      form: {
        text: aboutsectionData.text,
        photoMiddle: aboutsectionData.images.photoMiddle,
        photoBottom: aboutsectionData.images.photoBottom
      },
      files: {
        middle: null,
        bottom: null
      },
      status: { type: 'success', message: '' }
    }
  },
  async mounted () {
    try {
      const remote = await this.$supabase.getSection('about_home')
      if (remote) {
        this.form = {
          text: remote.text || this.form.text,
          photoMiddle: remote.photoMiddle || this.form.photoMiddle,
          photoBottom: remote.photoBottom || this.form.photoBottom
        }
      }
    } catch (e) {
      // fallback to static data
    }
  },
  methods: {
    onFileSelect (event, key) {
      const file = event.target.files[0]
      if (!file) { return }
      this.files[key] = file
      if (key === 'middle') {
        this.form.photoMiddle = URL.createObjectURL(file)
      } else {
        this.form.photoBottom = URL.createObjectURL(file)
      }
    },
    async save () {
      this.saving = true
      this.status = { type: 'info', message: '' }
      try {
        let photoMiddle = this.form.photoMiddle
        let photoBottom = this.form.photoBottom
        if (this.files.middle) {
          photoMiddle = await this.$supabase.uploadImage(this.files.middle, 'about')
        }
        if (this.files.bottom) {
          photoBottom = await this.$supabase.uploadImage(this.files.bottom, 'about')
        }
        await this.$supabase.saveSection('about_home', {
          text: this.form.text,
          photoMiddle,
          photoBottom
        })
        this.form.photoMiddle = photoMiddle
        this.form.photoBottom = photoBottom
        this.files = { middle: null, bottom: null }
        this.status = { type: 'success', message: 'Section « Qui sommes-nous ? » mise à jour avec succès.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        this.saving = false
      }
    }
  }
}
</script>

<style scoped>
.preview-img {
  height: 160px;
  object-fit: cover;
}
</style>
