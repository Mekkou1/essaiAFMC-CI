<template>
  <div class="card border-0 shadow-sm">
    <div class="card-header bg-white py-3">
      <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
        <i class="bi bi-broadcast me-2" style="color: #FB0683;" />
        Section « À la une » (Vidéo &amp; bandeau défilant)
      </h2>
    </div>
    <div class="card-body">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <form @submit.prevent="save">
        <div class="row g-3">
          <div class="col-md-6">
            <div class="mb-3">
              <label class="form-label fw-semibold">Titre à la une</label>
              <input v-model="form.featuredTitle" type="text" class="form-control" required>
            </div>
            <div class="mb-3">
              <label class="form-label fw-semibold">Lien YouTube (URL normale ou embed)</label>
              <input v-model="form.videoUrl" type="text" class="form-control" placeholder="https://www.youtube.com/watch?v=..." required>
              <div class="form-text">
                Converti automatiquement en lien embed YouTube.
              </div>
            </div>
            <div class="mb-3">
              <label class="form-label fw-semibold">Texte du bandeau défilant</label>
              <input v-model="form.marqueeText" type="text" class="form-control" required>
            </div>
            <button type="submit" class="btn text-white fw-semibold" style="background-color: #FB0683;" :disabled="saving">
              {{ saving ? 'Enregistrement...' : 'Enregistrer « À la une »' }}
            </button>
          </div>
          <div class="col-md-6">
            <label class="form-label fw-semibold">Aperçu</label>
            <div class="ratio ratio-16x9 rounded overflow-hidden shadow-sm">
              <iframe :src="embedUrl" allowfullscreen />
            </div>
          </div>
        </div>
      </form>
    </div>
  </div>
</template>

<script>
import { newsData } from '~/assets/data/newsData.js'

function toYoutubeEmbed (url) {
  if (!url) { return '' }
  if (url.includes('/embed/')) { return url }
  const watchMatch = url.match(/[?&]v=([^&]+)/)
  if (watchMatch && watchMatch[1]) {
    return 'https://www.youtube.com/embed/' + watchMatch[1]
  }
  const shortMatch = url.match(/youtu\.be\/([^?&]+)/)
  if (shortMatch && shortMatch[1]) {
    return 'https://www.youtube.com/embed/' + shortMatch[1]
  }
  return url
}

export default {
  name: 'AdminNewsVideo',
  data () {
    return {
      saving: false,
      form: {
        featuredTitle: newsData.featuredTitle,
        videoUrl: newsData.videoUrl,
        marqueeText: newsData.marqueeText
      },
      status: { type: 'success', message: '' }
    }
  },
  computed: {
    embedUrl () {
      return toYoutubeEmbed(this.form.videoUrl)
    }
  },
  async mounted () {
    try {
      const remote = await this.$supabase.getSection('news_video')
      if (remote) {
        this.form = {
          featuredTitle: remote.featuredTitle || this.form.featuredTitle,
          videoUrl: remote.videoUrl || this.form.videoUrl,
          marqueeText: remote.marqueeText || this.form.marqueeText
        }
      }
    } catch (e) {
      // fallback local
    }
  },
  methods: {
    async save () {
      this.saving = true
      this.status = { type: 'info', message: '' }
      try {
        const normalizedUrl = toYoutubeEmbed(this.form.videoUrl)
        await this.$supabase.saveSection('news_video', {
          featuredTitle: this.form.featuredTitle,
          videoUrl: normalizedUrl,
          marqueeText: this.form.marqueeText
        })
        this.form.videoUrl = normalizedUrl
        this.status = { type: 'success', message: 'Section « À la une » enregistrée avec succès.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        this.saving = false
      }
    }
  }
}
</script>
