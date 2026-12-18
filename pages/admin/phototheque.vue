<template>
  <div>
    <div class="page-banner py-4 text-white text-center">
      <div class="container">
        <h1 class="h3 fw-bold mb-0">
          Gestion de la Photothèque
        </h1>
      </div>
    </div>

    <div class="container mt-4">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <!-- Création d'album -->
      <div class="card border-0 shadow-sm mb-4">
        <div class="card-header bg-white py-3">
          <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
            Créer un nouvel album
          </h2>
        </div>
        <div class="card-body">
          <form class="row g-2 align-items-end" @submit.prevent="createAlbum">
            <div class="col-md-4">
              <label class="form-label small fw-semibold">Titre de l’album</label>
              <input v-model.trim="newAlbum.title" type="text" class="form-control" placeholder="Ex : Colloque 2026" required>
            </div>
            <div class="col-md-3">
              <label class="form-label small fw-semibold">Identifiant (URL)</label>
              <input v-model.trim="newAlbum.slug" type="text" class="form-control" placeholder="colloque-2026">
            </div>
            <div class="col-md-3">
              <label class="form-label small fw-semibold">Image de couverture</label>
              <input type="file" accept="image/*" class="form-control" @change="onCoverSelect">
            </div>
            <div class="col-md-2">
              <button type="submit" class="btn text-white w-100 fw-semibold" style="background-color: #FB0683;" :disabled="creatingAlbum">
                {{ creatingAlbum ? '...' : 'Créer' }}
              </button>
            </div>
          </form>
        </div>
      </div>

      <!-- Liste des albums et photos -->
      <div v-if="loading" class="text-center py-4 text-muted">
        Chargement de la photothèque...
      </div>

      <div v-for="album in albums" :key="album.slug" class="card border-0 shadow-sm mb-4">
        <div class="card-header bg-white d-flex flex-wrap justify-content-between align-items-center gap-2 py-3">
          <div class="d-flex align-items-center gap-2">
            <img :src="album.cover_image" :alt="album.title" class="rounded" style="width: 48px; height: 48px; object-fit: cover;">
            <div>
              <h3 class="h6 fw-bold mb-0" style="color: #02063F;">
                {{ album.title }}
              </h3>
              <small class="text-muted">slug : {{ album.slug }} — {{ albumPhotos(album.slug).length }} photo(s)</small>
            </div>
          </div>
          <div class="d-flex align-items-center gap-2">
            <label class="btn btn-sm btn-success mb-0">
              + Ajouter photo(s)
              <input type="file" accept="image/*" multiple class="d-none" @change="uploadPhotos($event, album.slug)">
            </label>
            <button v-if="album.id" class="btn btn-sm btn-outline-danger" @click="deleteAlbum(album)">
              Supprimer l’album
            </button>
          </div>
        </div>
        <div class="card-body">
          <div class="row g-2">
            <div v-for="photo in albumPhotos(album.slug)" :key="photo.id || photo.image_url" class="col-6 col-md-3 col-lg-2">
              <div class="position-relative border rounded overflow-hidden bg-light">
                <img :src="photo.image_url" :alt="photo.caption || album.title" class="w-100 photo-thumb">
                <button
                  v-if="photo.id"
                  type="button"
                  class="btn btn-danger btn-sm position-absolute top-0 end-0 m-1 py-0 px-1"
                  title="Supprimer"
                  @click="deletePhoto(photo)"
                >
                  ×
                </button>
              </div>
            </div>
          </div>
          <p v-if="albumPhotos(album.slug).length === 0" class="text-muted small mb-0">
            Aucune photo dans cet album pour le moment.
          </p>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { photoSections } from '~/assets/data/photothequeData'

function slugify (text) {
  return (text || '')
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036F]/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
}

export default {
  name: 'AdminPhotothequePage',
  layout: 'admin',
  data () {
    return {
      loading: true,
      creatingAlbum: false,
      albums: [],
      photos: [],
      newAlbum: { title: '', slug: '', file: null },
      status: { type: 'success', message: '' }
    }
  },
  head () {
    return {
      title: 'Admin Photothèque - AFEMC-CI'
    }
  },
  async mounted () {
    await this.loadData()
  },
  methods: {
    albumPhotos (slug) {
      return this.photos.filter(p => p.album_slug === slug)
    },
    async loadData () {
      this.loading = true
      try {
        if (this.$supabase && this.$supabase.isConfigured) {
          const [albums, photos] = await Promise.all([
            this.$supabase.select('photo_albums', 'select=*&order=sort_order.asc,created_at.asc'),
            this.$supabase.select('photos', 'select=*&order=sort_order.asc,created_at.asc')
          ])
          if (albums && albums.length > 0) {
            this.albums = albums
            this.photos = photos || []
            return
          }
        }
      } catch (err) {
        this.status = { type: 'warning', message: 'Chargement depuis les données locales : ' + err.message }
      } finally {
        this.loading = false
      }
      this.albums = Object.keys(photoSections).map((slug, idx) => ({
        id: null,
        slug,
        title: photoSections[slug].title,
        cover_image: photoSections[slug].photos[0] || '/images/audiance.jpg',
        sort_order: idx + 1
      }))
      const fallbackPhotos = []
      Object.keys(photoSections).forEach((slug) => {
        photoSections[slug].photos.forEach((url, idx) => {
          fallbackPhotos.push({ id: null, album_slug: slug, image_url: url, caption: '', sort_order: idx + 1 })
        })
      })
      this.photos = fallbackPhotos
    },
    onCoverSelect (event) {
      this.newAlbum.file = event.target.files[0] || null
    },
    async createAlbum () {
      const slug = this.newAlbum.slug ? slugify(this.newAlbum.slug) : slugify(this.newAlbum.title)
      if (!slug) {
        this.status = { type: 'warning', message: 'Titre invalide.' }
        return
      }
      this.creatingAlbum = true
      try {
        let coverImage = '/images/audiance.jpg'
        if (this.newAlbum.file) {
          coverImage = await this.$supabase.uploadImage(this.newAlbum.file, 'phototheque/' + slug)
        }
        const inserted = await this.$supabase.insert('photo_albums', {
          slug,
          title: this.newAlbum.title,
          cover_image: coverImage,
          sort_order: this.albums.length + 1
        })
        if (inserted && inserted[0]) {
          this.albums.push(inserted[0])
        }
        this.newAlbum = { title: '', slug: '', file: null }
        this.status = { type: 'success', message: 'Album créé avec succès.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        this.creatingAlbum = false
      }
    },
    async uploadPhotos (event, albumSlug) {
      const files = Array.prototype.slice.call(event.target.files || [])
      if (files.length === 0) { return }
      this.status = { type: 'info', message: 'Upload de ' + files.length + ' photo(s) en cours...' }
      try {
        let added = 0
        for (let i = 0; i < files.length; i++) {
          const url = await this.$supabase.uploadImage(files[i], 'phototheque/' + albumSlug)
          const inserted = await this.$supabase.insert('photos', {
            album_slug: albumSlug,
            image_url: url,
            caption: '',
            sort_order: this.albumPhotos(albumSlug).length + 1
          })
          if (inserted && inserted[0]) {
            this.photos.push(inserted[0])
            added++
          }
        }
        this.status = { type: 'success', message: added + ' photo(s) ajoutée(s) avec succès.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        event.target.value = ''
      }
    },
    async deletePhoto (photo) {
      if (!confirm('Supprimer cette photo ?')) { return }
      try {
        await this.$supabase.remove('photos', 'id=eq.' + photo.id)
        this.photos = this.photos.filter(p => p.id !== photo.id)
        this.status = { type: 'success', message: 'Photo supprimée.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      }
    },
    async deleteAlbum (album) {
      if (!confirm('Supprimer l’album « ' + album.title + ' » et toutes ses photos ?')) { return }
      try {
        await this.$supabase.remove('photo_albums', 'id=eq.' + album.id)
        this.albums = this.albums.filter(a => a.id !== album.id)
        this.photos = this.photos.filter(p => p.album_slug !== album.slug)
        this.status = { type: 'success', message: 'Album supprimé.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      }
    }
  }
}
</script>

<style scoped>
.page-banner {
  background-color: #02063F;
}
.photo-thumb {
  height: 110px;
  object-fit: cover;
}
</style>
