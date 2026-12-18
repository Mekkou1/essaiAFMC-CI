<template>
  <div>
    <div class="page-banner py-4 text-white text-center">
      <div class="container">
        <h1 class="h3 fw-bold mb-0">
          Gestion de la Vidéothèque
        </h1>
      </div>
    </div>

    <div class="container mt-4">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <!-- Ajout de vidéo -->
      <div class="card border-0 shadow-sm mb-4">
        <div class="card-header bg-white py-3">
          <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
            Ajouter une vidéo YouTube
          </h2>
        </div>
        <div class="card-body">
          <form class="row g-2" @submit.prevent="addVideo">
            <div class="col-md-4">
              <label class="form-label small fw-semibold">Lien YouTube ou ID</label>
              <input v-model.trim="newVideo.url" type="text" class="form-control" placeholder="https://www.youtube.com/watch?v=..." required>
            </div>
            <div class="col-md-4">
              <label class="form-label small fw-semibold">Titre</label>
              <input v-model.trim="newVideo.title" type="text" class="form-control" required>
            </div>
            <div class="col-md-4">
              <label class="form-label small fw-semibold">Description</label>
              <input v-model.trim="newVideo.description" type="text" class="form-control">
            </div>
            <div class="col-12">
              <button type="submit" class="btn text-white fw-semibold" style="background-color: #FB0683;" :disabled="adding">
                {{ adding ? 'Ajout...' : 'Ajouter la vidéo' }}
              </button>
            </div>
          </form>
        </div>
      </div>

      <!-- Liste des vidéos -->
      <div v-if="loading" class="text-center py-4 text-muted">
        Chargement...
      </div>

      <div v-else class="row g-3">
        <div v-for="(video, index) in videos" :key="video.id || ('v-' + index)" class="col-md-6 col-lg-4">
          <div class="card border-0 shadow-sm h-100">
            <div class="ratio ratio-16x9">
              <iframe :src="'https://www.youtube.com/embed/' + video.youtube_id" allowfullscreen />
            </div>
            <div class="card-body">
              <input v-model="video.title" type="text" class="form-control form-control-sm mb-2" placeholder="Titre">
              <textarea v-model="video.description" class="form-control form-control-sm mb-2" rows="2" placeholder="Description" />
              <input v-model="video.youtube_id" type="text" class="form-control form-control-sm mb-2" placeholder="ID YouTube">
              <div class="d-flex gap-2">
                <button class="btn btn-sm btn-success flex-grow-1" :disabled="video._saving" @click="saveVideo(video, index)">
                  {{ video._saving ? '...' : 'Sauvegarder' }}
                </button>
                <button class="btn btn-sm btn-outline-danger" :disabled="video._saving" @click="deleteVideo(video, index)">
                  <i class="bi bi-trash" />
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { videos as defaultVideos } from '~/assets/data/videogalleryData'

function extractYoutubeId (input) {
  if (!input) { return '' }
  const trimmed = input.trim()
  const watchMatch = trimmed.match(/[?&]v=([^&]+)/)
  if (watchMatch && watchMatch[1]) { return watchMatch[1] }
  const shortMatch = trimmed.match(/youtu\.be\/([^?&]+)/)
  if (shortMatch && shortMatch[1]) { return shortMatch[1] }
  const embedMatch = trimmed.match(/\/embed\/([^?&]+)/)
  if (embedMatch && embedMatch[1]) { return embedMatch[1] }
  return trimmed
}

export default {
  name: 'AdminVideothequePage',
  layout: 'admin',
  data () {
    return {
      loading: true,
      adding: false,
      videos: [],
      newVideo: { url: '', title: '', description: '' },
      status: { type: 'success', message: '' }
    }
  },
  head () {
    return {
      title: 'Admin Vidéothèque - AFEMC-CI'
    }
  },
  async mounted () {
    await this.loadData()
  },
  methods: {
    async loadData () {
      this.loading = true
      try {
        if (this.$supabase && this.$supabase.isConfigured) {
          const rows = await this.$supabase.select('videos', 'select=*&order=sort_order.asc,created_at.asc')
          if (rows && rows.length > 0) {
            this.videos = rows.map(r => Object.assign({}, r, { _saving: false }))
            return
          }
        }
      } catch (err) {
        this.status = { type: 'warning', message: 'Chargement depuis les données locales : ' + err.message }
      } finally {
        this.loading = false
      }
      this.videos = defaultVideos.map((v, idx) => ({
        id: null,
        youtube_id: v.youtubeId,
        title: v.title,
        description: v.description,
        sort_order: idx + 1,
        _saving: false
      }))
    },
    async addVideo () {
      const youtubeId = extractYoutubeId(this.newVideo.url)
      if (!youtubeId) {
        this.status = { type: 'warning', message: 'Lien ou ID YouTube invalide.' }
        return
      }
      this.adding = true
      try {
        const inserted = await this.$supabase.insert('videos', {
          youtube_id: youtubeId,
          title: this.newVideo.title,
          description: this.newVideo.description,
          sort_order: this.videos.length + 1
        })
        if (inserted && inserted[0]) {
          this.videos.push(Object.assign({}, inserted[0], { _saving: false }))
        }
        this.newVideo = { url: '', title: '', description: '' }
        this.status = { type: 'success', message: 'Vidéo ajoutée avec succès.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        this.adding = false
      }
    },
    async saveVideo (video, index) {
      this.$set(video, '_saving', true)
      try {
        const payload = {
          youtube_id: extractYoutubeId(video.youtube_id),
          title: video.title,
          description: video.description,
          sort_order: index + 1
        }
        if (video.id) {
          await this.$supabase.update('videos', 'id=eq.' + video.id, payload)
        } else {
          const inserted = await this.$supabase.insert('videos', payload)
          if (inserted && inserted[0]) {
            this.$set(video, 'id', inserted[0].id)
          }
        }
        this.$set(video, 'youtube_id', payload.youtube_id)
        this.status = { type: 'success', message: 'Vidéo sauvegardée.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        this.$set(video, '_saving', false)
      }
    },
    async deleteVideo (video, index) {
      if (!confirm('Supprimer cette vidéo ?')) { return }
      if (!video.id) {
        this.videos.splice(index, 1)
        return
      }
      this.$set(video, '_saving', true)
      try {
        await this.$supabase.remove('videos', 'id=eq.' + video.id)
        this.videos.splice(index, 1)
        this.status = { type: 'success', message: 'Vidéo supprimée.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
        this.$set(video, '_saving', false)
      }
    }
  }
}
</script>

<style scoped>
.page-banner {
  background-color: #02063F;
}
</style>
