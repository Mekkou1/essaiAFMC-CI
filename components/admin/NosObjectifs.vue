<template>
  <div class="card border-0 shadow-sm">
    <div class="card-header bg-white d-flex justify-content-between align-items-center py-3">
      <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
        <i class="bi bi-bullseye me-2" style="color: #FB0683;" />
        Nos objectifs
      </h2>
      <button class="btn btn-sm btn-outline-primary" @click="addObjective">
        + Ajouter un groupe
      </button>
    </div>
    <div class="card-body">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <div v-if="loading" class="text-center py-3 text-muted">
        Chargement...
      </div>

      <div v-else class="row g-3">
        <div v-for="(obj, index) in objectives" :key="obj.id || ('obj-' + index)" class="col-md-4">
          <div class="border rounded p-3 h-100 bg-light">
            <img :src="obj.image_url" :alt="obj.title" class="img-fluid rounded mb-2 obj-preview">
            <div class="mb-2">
              <label class="form-label small fw-semibold mb-1">Titre</label>
              <input v-model="obj.title" type="text" class="form-control form-control-sm">
            </div>
            <div class="mb-2">
              <label class="form-label small fw-semibold mb-1">Points (un par ligne)</label>
              <textarea v-model="obj._itemsText" class="form-control form-control-sm" rows="4" />
            </div>
            <div class="mb-2">
              <label class="form-label small fw-semibold mb-1">Image de fond</label>
              <input type="file" accept="image/*" class="form-control form-control-sm" @change="onFileSelect($event, index)">
            </div>
            <div class="d-flex gap-2">
              <button class="btn btn-sm btn-success flex-grow-1" :disabled="obj._saving" @click="saveObjective(index)">
                {{ obj._saving ? '...' : 'Sauvegarder' }}
              </button>
              <button class="btn btn-sm btn-outline-danger" :disabled="obj._saving" @click="deleteObjective(index)">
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
import { objectivesData } from '~/assets/data/objectivesData.js'

const DEFAULT_FALLBACK_IMAGES = [
  '/images/TROPHEE.jpeg',
  '/images/climat.jpg',
  '/images/microscope.png'
]

export default {
  name: 'AdminNosObjectifs',
  data () {
    return {
      loading: true,
      objectives: [],
      status: { type: 'success', message: '' }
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
          const rows = await this.$supabase.select('objectives', 'select=*&order=sort_order.asc,created_at.asc')
          if (rows && rows.length > 0) {
            this.objectives = rows.map(r => Object.assign({}, r, {
              _itemsText: Array.isArray(r.items) ? r.items.join('\n') : '',
              _file: null,
              _saving: false
            }))
            return
          }
        }
      } catch (err) {
        this.status = { type: 'warning', message: 'Chargement depuis les données locales : ' + err.message }
      } finally {
        this.loading = false
      }
      this.objectives = objectivesData.objectivesGroups.map((g, idx) => ({
        id: null,
        title: g.title,
        items: g.objectives.slice(),
        image_url: DEFAULT_FALLBACK_IMAGES[idx] || '/images/TROPHEE.jpeg',
        sort_order: idx + 1,
        _itemsText: g.objectives.join('\n'),
        _file: null,
        _saving: false
      }))
    },
    addObjective () {
      this.objectives.push({
        id: null,
        title: 'Nouvel objectif',
        items: [],
        image_url: '/images/TROPHEE.jpeg',
        sort_order: this.objectives.length + 1,
        _itemsText: '',
        _file: null,
        _saving: false
      })
    },
    onFileSelect (event, index) {
      const file = event.target.files[0]
      if (!file) { return }
      this.$set(this.objectives[index], '_file', file)
      this.$set(this.objectives[index], 'image_url', URL.createObjectURL(file))
    },
    async saveObjective (index) {
      const obj = this.objectives[index]
      this.$set(obj, '_saving', true)
      try {
        let imageUrl = obj.image_url
        if (obj._file) {
          imageUrl = await this.$supabase.uploadImage(obj._file, 'objectives')
        }
        const items = (obj._itemsText || '')
          .split('\n')
          .map(line => line.trim())
          .filter(Boolean)
        const payload = {
          title: obj.title,
          items,
          image_url: imageUrl,
          sort_order: index + 1
        }
        if (obj.id) {
          await this.$supabase.update('objectives', 'id=eq.' + obj.id, payload)
        } else {
          const inserted = await this.$supabase.insert('objectives', payload)
          if (inserted && inserted[0]) {
            this.$set(obj, 'id', inserted[0].id)
          }
        }
        this.$set(obj, 'image_url', imageUrl)
        this.$set(obj, 'items', items)
        this.$set(obj, '_file', null)
        this.status = { type: 'success', message: 'Objectif « ' + obj.title + ' » sauvegardé.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        this.$set(obj, '_saving', false)
      }
    },
    async deleteObjective (index) {
      const obj = this.objectives[index]
      if (!confirm('Supprimer cet objectif ?')) { return }
      if (!obj.id) {
        this.objectives.splice(index, 1)
        return
      }
      this.$set(obj, '_saving', true)
      try {
        await this.$supabase.remove('objectives', 'id=eq.' + obj.id)
        this.objectives.splice(index, 1)
        this.status = { type: 'success', message: 'Objectif supprimé.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
        this.$set(obj, '_saving', false)
      }
    }
  }
}
</script>

<style scoped>
.obj-preview {
  height: 120px;
  width: 100%;
  object-fit: cover;
}
</style>
