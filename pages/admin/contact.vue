<template>
  <div>
    <div class="page-banner py-4 text-white text-center">
      <div class="container">
        <h1 class="h3 fw-bold mb-0">
          Gestion du Contact &amp; Messagerie
        </h1>
      </div>
    </div>

    <div class="container mt-4">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <!-- Coordonnées & réseaux sociaux -->
      <div class="card border-0 shadow-sm mb-4">
        <div class="card-header bg-white py-3">
          <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
            Coordonnées affichées sur le site
          </h2>
        </div>
        <div class="card-body">
          <form class="row g-3" @submit.prevent="saveContactInfo">
            <div class="col-md-6">
              <label class="form-label small fw-semibold">Adresse / Siège</label>
              <input v-model="info.address" type="text" class="form-control">
            </div>
            <div class="col-md-6">
              <label class="form-label small fw-semibold">E-mail officiel</label>
              <input v-model="info.email" type="email" class="form-control">
            </div>
            <div class="col-md-6">
              <label class="form-label small fw-semibold">Téléphones</label>
              <input v-model="info.phones" type="text" class="form-control">
            </div>
            <div class="col-md-6">
              <label class="form-label small fw-semibold">Lien Facebook</label>
              <input v-model="info.facebook" type="url" class="form-control" placeholder="https://facebook.com/...">
            </div>
            <div class="col-md-6">
              <label class="form-label small fw-semibold">Lien Instagram</label>
              <input v-model="info.instagram" type="url" class="form-control" placeholder="https://instagram.com/...">
            </div>
            <div class="col-md-6">
              <label class="form-label small fw-semibold">Lien LinkedIn</label>
              <input v-model="info.linkedin" type="url" class="form-control" placeholder="https://linkedin.com/...">
            </div>
            <div class="col-12">
              <button type="submit" class="btn text-white fw-semibold" style="background-color: #FB0683;" :disabled="savingInfo">
                {{ savingInfo ? 'Enregistrement...' : 'Enregistrer les coordonnées' }}
              </button>
            </div>
          </form>
        </div>
      </div>

      <!-- Messages reçus -->
      <div class="card border-0 shadow-sm mb-4">
        <div class="card-header bg-white d-flex justify-content-between align-items-center py-3">
          <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
            Messages reçus ({{ messages.length }})
          </h2>
          <button class="btn btn-sm btn-outline-primary" @click="loadMessages">
            Actualiser
          </button>
        </div>
        <div class="card-body">
          <div v-if="loadingMessages" class="text-center py-3 text-muted">
            Chargement des messages...
          </div>
          <div v-else-if="messages.length === 0" class="text-muted small">
            Aucun message reçu pour le moment.
          </div>
          <div v-else class="table-responsive">
            <table class="table table-hover align-middle small">
              <thead>
                <tr>
                  <th>Date</th>
                  <th>Expéditeur</th>
                  <th>Objet</th>
                  <th>Message</th>
                  <th class="text-end">
                    Action
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="msg in messages" :key="msg.id" :class="{ 'table-light': msg.is_read }">
                  <td class="text-nowrap">
                    {{ formatDate(msg.created_at) }}
                  </td>
                  <td>
                    <strong>{{ msg.nom }} {{ msg.prenom }}</strong><br>
                    <a :href="'mailto:' + msg.email">{{ msg.email }}</a><br>
                    <span v-if="msg.telephone" class="text-muted">{{ msg.telephone }}</span>
                  </td>
                  <td>
                    <span v-if="!msg.is_read" class="badge bg-danger me-1">Nouveau</span>
                    {{ msg.objet }}
                  </td>
                  <td style="max-width: 340px; white-space: pre-wrap;">
                    {{ msg.message }}
                  </td>
                  <td class="text-end text-nowrap">
                    <button v-if="!msg.is_read" class="btn btn-sm btn-outline-success me-1" @click="markRead(msg)">
                      Lu
                    </button>
                    <button class="btn btn-sm btn-outline-danger" @click="deleteMessage(msg)">
                      Supprimer
                    </button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'AdminContactPage',
  layout: 'admin',
  data () {
    return {
      savingInfo: false,
      loadingMessages: true,
      info: {
        address: 'Ecole Normale Supérieure d\'Abidjan',
        email: 'afemcci@gmail.com',
        phones: '0778094874 / 0789790600',
        facebook: '',
        instagram: '',
        linkedin: ''
      },
      messages: [],
      status: { type: 'success', message: '' }
    }
  },
  head () {
    return {
      title: 'Admin Contact - AFEMC-CI'
    }
  },
  async mounted () {
    await Promise.all([this.loadInfo(), this.loadMessages()])
  },
  methods: {
    formatDate (iso) {
      if (!iso) { return '' }
      return new Date(iso).toLocaleDateString('fr-FR', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      })
    },
    async loadInfo () {
      try {
        const remote = await this.$supabase.getSection('contact_info')
        if (remote) {
          this.info = Object.assign({}, this.info, remote)
        }
      } catch (e) {
        // fallback
      }
    },
    async saveContactInfo () {
      this.savingInfo = true
      try {
        await this.$supabase.saveSection('contact_info', this.info)
        this.status = { type: 'success', message: 'Coordonnées enregistrées avec succès.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        this.savingInfo = false
      }
    },
    async loadMessages () {
      this.loadingMessages = true
      try {
        if (this.$supabase && this.$supabase.isConfigured) {
          const rows = await this.$supabase.select('contact_messages', 'select=*&order=created_at.desc')
          this.messages = rows || []
        }
      } catch (err) {
        this.status = { type: 'warning', message: 'Impossible de charger les messages : ' + err.message }
      } finally {
        this.loadingMessages = false
      }
    },
    async markRead (msg) {
      try {
        await this.$supabase.update('contact_messages', 'id=eq.' + msg.id, { is_read: true })
        this.$set(msg, 'is_read', true)
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      }
    },
    async deleteMessage (msg) {
      if (!confirm('Supprimer ce message ?')) { return }
      try {
        await this.$supabase.remove('contact_messages', 'id=eq.' + msg.id)
        this.messages = this.messages.filter(m => m.id !== msg.id)
        this.status = { type: 'success', message: 'Message supprimé.' }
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
</style>
