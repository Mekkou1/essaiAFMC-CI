<template>
  <div class="card border-0 shadow-sm">
    <div class="card-header bg-white py-3">
      <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
        <i class="bi bi-compass me-2" style="color: #FB0683;" />
        Nos Missions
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
              <label class="form-label fw-semibold">Titre introductif</label>
              <input v-model="form.title" type="text" class="form-control" required>
            </div>
            <div class="mb-3">
              <label class="form-label fw-semibold">Liste des missions (une par ligne)</label>
              <textarea v-model="missionsText" class="form-control" rows="5" required />
            </div>
            <div class="mb-3">
              <label class="form-label fw-semibold">Texte complémentaire</label>
              <textarea v-model="form.additionalInfo" class="form-control" rows="2" />
            </div>
          </div>
          <div class="col-md-4 text-center">
            <label class="form-label fw-semibold d-block">Image des missions</label>
            <img :src="form.imageUrl" :alt="form.imageAlt" class="img-thumbnail rounded-circle mb-2 mission-preview">
            <input type="file" accept="image/*" class="form-control form-control-sm mb-2" @change="onFileSelect">
            <input v-model="form.imageAlt" type="text" class="form-control form-control-sm" placeholder="Texte alternatif (SEO)">
          </div>
        </div>
        <button type="submit" class="btn text-white fw-semibold mt-2" style="background-color: #FB0683;" :disabled="saving">
          {{ saving ? 'Enregistrement...' : 'Enregistrer les missions' }}
        </button>
      </form>
    </div>
  </div>
</template>

<script>
import { missionData } from '~/assets/data/missionsData.js'

export default {
  name: 'AdminMissionVue',
  data () {
    return {
      saving: false,
      file: null,
      missionsText: missionData.missions.join('\n'),
      form: {
        title: missionData.title,
        additionalInfo: missionData.additionalInfo,
        imageUrl: '/images/missions.png',
        imageAlt: missionData.imageAlt
      },
      status: { type: 'success', message: '' }
    }
  },
  async mounted () {
    try {
      const remote = await this.$supabase.getSection('missions')
      if (remote) {
        this.form = {
          title: remote.title || this.form.title,
          additionalInfo: remote.additionalInfo || this.form.additionalInfo,
          imageUrl: remote.imageUrl || this.form.imageUrl,
          imageAlt: remote.imageAlt || this.form.imageAlt
        }
        if (Array.isArray(remote.missions)) {
          this.missionsText = remote.missions.join('\n')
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
          imageUrl = await this.$supabase.uploadImage(this.file, 'missions')
        }
        const missions = this.missionsText
          .split('\n')
          .map(m => m.trim())
          .filter(Boolean)
        await this.$supabase.saveSection('missions', {
          title: this.form.title,
          missions,
          additionalInfo: this.form.additionalInfo,
          imageUrl,
          imageAlt: this.form.imageAlt
        })
        this.form.imageUrl = imageUrl
        this.file = null
        this.status = { type: 'success', message: 'Missions enregistrées avec succès.' }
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
.mission-preview {
  width: 180px;
  height: 180px;
  object-fit: cover;
  border: 4px solid #FB0683;
}
</style>
