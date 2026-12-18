<template>
  <div class="card border-0 shadow-sm">
    <div class="card-header bg-white py-3">
      <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
        <i class="bi bi-info-circle me-2" style="color: #FB0683;" />
        Pourquoi l’AFEMC-CI ?
      </h2>
    </div>
    <div class="card-body">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <form @submit.prevent="save">
        <div class="row g-3">
          <div class="col-md-8">
            <div class="mb-3">
              <label class="form-label fw-semibold">Titre</label>
              <input v-model="form.heading" type="text" class="form-control" required>
            </div>
            <div class="mb-3">
              <label class="form-label fw-semibold">Contenu</label>
              <textarea v-model="form.content" class="form-control" rows="8" required />
            </div>
          </div>
          <div class="col-md-4 text-center">
            <label class="form-label fw-semibold d-block">Image illustrant la présentation</label>
            <img :src="form.imageUrl" :alt="form.imageAlt" class="img-thumbnail rounded-circle mb-2 pres-preview">
            <input type="file" accept="image/*" class="form-control form-control-sm mb-2" @change="onFileSelect">
            <input v-model="form.imageAlt" type="text" class="form-control form-control-sm" placeholder="Texte alternatif (SEO)">
          </div>
        </div>
        <button type="submit" class="btn text-white fw-semibold mt-2" style="background-color: #FB0683;" :disabled="saving">
          {{ saving ? 'Enregistrement...' : 'Enregistrer la présentation' }}
        </button>
      </form>
    </div>
  </div>
</template>

<script>
import { presentationData } from '~/assets/data/presentationData.js'

export default {
  name: 'AdminPresentationVue',
  data () {
    return {
      saving: false,
      file: null,
      form: {
        heading: presentationData.heading,
        content: presentationData.content,
        imageUrl: presentationData.imageUrl,
        imageAlt: presentationData.imageAlt
      },
      status: { type: 'success', message: '' }
    }
  },
  async mounted () {
    try {
      const remote = await this.$supabase.getSection('presentation')
      if (remote) {
        this.form = {
          heading: remote.heading || this.form.heading,
          content: remote.content || this.form.content,
          imageUrl: remote.imageUrl || this.form.imageUrl,
          imageAlt: remote.imageAlt || this.form.imageAlt
        }
      }
    } catch (e) {
      // fallback
    }
  },
  methods: {
    onFileSelect (event) {
      const file = event.target.files[0]
      if (!file) { return }
      this.file = file
      this.form.imageUrl = URL.createObjectURL(file)
    },
    async save () {
      this.saving = true
      this.status = { type: 'info', message: '' }
      try {
        let imageUrl = this.form.imageUrl
        if (this.file) {
          imageUrl = await this.$supabase.uploadImage(this.file, 'presentation')
        }
        await this.$supabase.saveSection('presentation', {
          heading: this.form.heading,
          content: this.form.content,
          imageUrl,
          imageAlt: this.form.imageAlt
        })
        this.form.imageUrl = imageUrl
        this.file = null
        this.status = { type: 'success', message: 'Présentation enregistrée avec succès.' }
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
.pres-preview {
  width: 180px;
  height: 180px;
  object-fit: cover;
  border: 4px solid #FB0683;
}
</style>
