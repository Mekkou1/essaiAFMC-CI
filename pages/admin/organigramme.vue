<template>
  <div>
    <div class="page-banner py-4 text-white text-center">
      <div class="container">
        <h1 class="h3 fw-bold mb-0">
          Gestion de l’Organigramme
        </h1>
      </div>
    </div>

    <div class="container mt-4">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <!-- Bureau Exécutif -->
      <div class="card border-0 shadow-sm mb-4">
        <div class="card-header bg-white d-flex justify-content-between align-items-center py-3">
          <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
            Bureau Exécutif
          </h2>
          <button class="btn btn-sm btn-outline-primary" @click="addMember('bureau')">
            + Ajouter un membre
          </button>
        </div>
        <div class="card-body">
          <div v-if="loading" class="text-center py-3 text-muted">
            Chargement...
          </div>
          <div v-else class="row g-3">
            <div v-for="(member, index) in bureauMembers" :key="member.id || ('b-' + index)" class="col-md-4 col-lg-3">
              <div class="border rounded p-2 h-100 bg-light text-center">
                <img :src="member.photo_url" :alt="member.name" class="rounded-circle mb-2 member-photo">
                <input v-model="member.name" type="text" class="form-control form-control-sm mb-2" placeholder="Nom complet">
                <input v-model="member.position" type="text" class="form-control form-control-sm mb-2" placeholder="Poste">
                <input type="file" accept="image/*" class="form-control form-control-sm mb-2" @change="onFileSelect($event, member)">
                <div class="d-flex gap-2">
                  <button class="btn btn-sm btn-success flex-grow-1" :disabled="member._saving" @click="saveMember(member, index)">
                    {{ member._saving ? '...' : 'Sauver' }}
                  </button>
                  <button class="btn btn-sm btn-outline-danger" :disabled="member._saving" @click="deleteMember(member, 'bureau')">
                    <i class="bi bi-trash" />
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Présidentes honoraires -->
      <div class="card border-0 shadow-sm mb-4">
        <div class="card-header bg-white d-flex justify-content-between align-items-center py-3">
          <h2 class="h5 fw-bold mb-0" style="color: #02063F;">
            Présidentes Honoraires
          </h2>
          <button class="btn btn-sm btn-outline-primary" @click="addMember('honoraire')">
            + Ajouter une présidente honoraire
          </button>
        </div>
        <div class="card-body">
          <div v-if="loading" class="text-center py-3 text-muted">
            Chargement...
          </div>
          <div v-else class="row g-3">
            <div v-for="(member, index) in honoraireMembers" :key="member.id || ('h-' + index)" class="col-md-4 col-lg-3">
              <div class="border rounded p-2 h-100 bg-light text-center">
                <img :src="member.photo_url" :alt="member.name" class="rounded-circle mb-2 member-photo">
                <input v-model="member.name" type="text" class="form-control form-control-sm mb-2" placeholder="Nom complet">
                <input v-model="member.position" type="text" class="form-control form-control-sm mb-2" placeholder="Mandat">
                <input type="file" accept="image/*" class="form-control form-control-sm mb-2" @change="onFileSelect($event, member)">
                <div class="d-flex gap-2">
                  <button class="btn btn-sm btn-success flex-grow-1" :disabled="member._saving" @click="saveMember(member, index)">
                    {{ member._saving ? '...' : 'Sauver' }}
                  </button>
                  <button class="btn btn-sm btn-outline-danger" :disabled="member._saving" @click="deleteMember(member, 'honoraire')">
                    <i class="bi bi-trash" />
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
const DEFAULT_BUREAU = [
  { category: 'bureau', name: 'Dr(MC) NOBAH KACOU-WODJE', position: 'Présidente', photo_url: '/images/presidenteok.jpg' },
  { category: 'bureau', name: 'Dr(MC) OUATTARA FATOU SCHERAZADE EPSE SORO', position: 'Vice-Présidente', photo_url: '/images/vicepresidente.png' },
  { category: 'bureau', name: 'Dr(MC) SEU NETTO MIREILLE ANOI', position: 'Secrétaire à l’organisation', photo_url: '/images/secretaire a l organisation.png' },
  { category: 'bureau', name: 'Dr (MC) BEDE AFFOUE LUCIE BAGAYOKO', position: 'Secrétaire adjointe à l’organisation', photo_url: '/images/secretaire a l organisation adjoint.png' },
  { category: 'bureau', name: 'Dr(MC) TAPE PULCHERIE KOFFI', position: 'Secrétaire administrative', photo_url: '/images/secretaire administrative.png' },
  { category: 'bureau', name: 'Dr(MCA) MELANIE TIA', position: 'Secrétaire administrative adjointe', photo_url: '/images/secretaire administrative adjoint.png' },
  { category: 'bureau', name: 'Dr(MC) ADAYE AKOUA ASUINTA', position: 'Secrétaire scientifique', photo_url: '/images/secretaire scientifique.png' },
  { category: 'bureau', name: 'Dr(MR) MGBESSO NADEGE KOUADIO', position: 'Secrétaire scientifique adjointe', photo_url: '/images/secretaire scientifique adjoint.png' },
  { category: 'bureau', name: 'Dr AMALACHI N’CHO YAYO', position: 'Trésorière générale', photo_url: '/images/tresoriere generale.png' },
  { category: 'bureau', name: 'Dr OUATTARA ANNETTE', position: 'Trésorière générale adjointe', photo_url: '/images/ANNETTE.jpg' }
]

const DEFAULT_HONORAIRE = [
  { category: 'honoraire', name: 'PROFESSEURE TIDOU ABIBA SANOGO EPSE KONE', position: 'Présidente de 1996 à 2015', photo_url: '/images/tidou.png' },
  { category: 'honoraire', name: 'PROFESSEURE RITA KAKOU EPSE YAO', position: 'Présidente de 2016 à 2022', photo_url: '/images/rita yao.png' }
]

export default {
  name: 'AdminOrganigrammePage',
  layout: 'admin',
  data () {
    return {
      loading: true,
      bureauMembers: [],
      honoraireMembers: [],
      status: { type: 'success', message: '' }
    }
  },
  head () {
    return {
      title: 'Admin Organigramme - AFEMC-CI'
    }
  },
  async mounted () {
    await this.loadMembers()
  },
  methods: {
    decorate (list) {
      return list.map((m, idx) => Object.assign({
        id: null,
        sort_order: idx + 1,
        _file: null,
        _saving: false
      }, m))
    },
    async loadMembers () {
      this.loading = true
      try {
        if (this.$supabase && this.$supabase.isConfigured) {
          const rows = await this.$supabase.select('executive_members', 'select=*&order=sort_order.asc,created_at.asc')
          if (rows && rows.length > 0) {
            this.bureauMembers = this.decorate(rows.filter(r => r.category === 'bureau'))
            this.honoraireMembers = this.decorate(rows.filter(r => r.category === 'honoraire'))
            return
          }
        }
      } catch (err) {
        this.status = { type: 'warning', message: 'Chargement depuis les données locales : ' + err.message }
      } finally {
        this.loading = false
      }
      this.bureauMembers = this.decorate(DEFAULT_BUREAU)
      this.honoraireMembers = this.decorate(DEFAULT_HONORAIRE)
    },
    addMember (category) {
      const target = category === 'bureau' ? this.bureauMembers : this.honoraireMembers
      target.push({
        id: null,
        category,
        name: '',
        position: '',
        photo_url: '/images/logo-AFEM-CI2.png',
        sort_order: target.length + 1,
        _file: null,
        _saving: false
      })
    },
    onFileSelect (event, member) {
      const file = event.target.files[0]
      if (!file) { return }
      this.$set(member, '_file', file)
      this.$set(member, 'photo_url', URL.createObjectURL(file))
    },
    async saveMember (member, index) {
      if (!member.name || !member.position) {
        this.status = { type: 'warning', message: 'Veuillez renseigner le nom et le poste.' }
        return
      }
      this.$set(member, '_saving', true)
      try {
        let photoUrl = member.photo_url
        if (member._file) {
          photoUrl = await this.$supabase.uploadImage(member._file, 'organigramme')
        }
        const payload = {
          category: member.category,
          name: member.name.trim(),
          position: member.position.trim(),
          photo_url: photoUrl,
          sort_order: index + 1
        }
        if (member.id) {
          await this.$supabase.update('executive_members', 'id=eq.' + member.id, payload)
        } else {
          const inserted = await this.$supabase.insert('executive_members', payload)
          if (inserted && inserted[0]) {
            this.$set(member, 'id', inserted[0].id)
          }
        }
        this.$set(member, 'photo_url', photoUrl)
        this.$set(member, '_file', null)
        this.status = { type: 'success', message: 'Membre « ' + member.name + ' » enregistré.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
      } finally {
        this.$set(member, '_saving', false)
      }
    },
    async deleteMember (member, category) {
      if (!confirm('Supprimer ' + (member.name || 'ce membre') + ' ?')) { return }
      const target = category === 'bureau' ? this.bureauMembers : this.honoraireMembers
      const idx = target.indexOf(member)
      if (!member.id) {
        if (idx !== -1) { target.splice(idx, 1) }
        return
      }
      this.$set(member, '_saving', true)
      try {
        await this.$supabase.remove('executive_members', 'id=eq.' + member.id)
        if (idx !== -1) { target.splice(idx, 1) }
        this.status = { type: 'success', message: 'Membre supprimé.' }
      } catch (err) {
        this.status = { type: 'danger', message: err.message }
        this.$set(member, '_saving', false)
      }
    }
  }
}
</script>

<style scoped>
.page-banner {
  background-color: #02063F;
}
.member-photo {
  width: 96px;
  height: 96px;
  object-fit: cover;
  border: 3px solid #FB0683;
}
</style>
