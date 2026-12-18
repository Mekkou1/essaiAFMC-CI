<template>
  <div>
    <div class="page-banner py-4 text-white text-center">
      <div class="container">
        <h1 class="h3 fw-bold mb-0">
          Gestion de « Structure et Fonctionnement »
        </h1>
      </div>
    </div>

    <div class="container mt-4">
      <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
        {{ status.message }}
      </div>

      <div class="card border-0 shadow-sm mb-4">
        <div class="card-body">
          <div class="mb-3">
            <label class="form-label fw-semibold">Texte d’introduction</label>
            <textarea v-model="form.intro" class="form-control" rows="3" />
          </div>

          <div class="d-flex justify-content-between align-items-center mb-2">
            <h2 class="h6 fw-bold mb-0" style="color: #02063F;">
              Organes de l’association
            </h2>
            <button type="button" class="btn btn-sm btn-outline-primary" @click="addOrgan">
              + Ajouter un organe
            </button>
          </div>

          <div v-for="(organ, index) in form.organs" :key="index" class="border rounded p-3 mb-2 bg-light">
            <div class="d-flex justify-content-between align-items-center mb-2">
              <strong class="small">Organe {{ index + 1 }}</strong>
              <button type="button" class="btn btn-sm btn-outline-danger py-0 px-2" @click="removeOrgan(index)">
                Supprimer
              </button>
            </div>
            <input v-model="organ.title" type="text" class="form-control form-control-sm mb-2" placeholder="Nom de l'organe">
            <textarea v-model="organ.text" class="form-control form-control-sm" rows="3" placeholder="Description" />
          </div>

          <button class="btn text-white fw-semibold mt-3" style="background-color: #FB0683;" :disabled="saving" @click="save">
            {{ saving ? 'Enregistrement...' : 'Enregistrer la structure' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
const DEFAULT_STRUCTURE = {
  intro: 'L’Association des Femmes Chercheures de Côte d’Ivoire est constituée de six (6) organes : Assemblée Générale (AG), Bureau Exécutif (BE), Comité d’Orientation Scientifique (COS), Secrétariats de Sections (SS), Points Focaux (PF), Commissariat aux Comptes (CC).',
  organs: [
    {
      title: 'Assemblée Générale',
      text: 'C’est l’organe suprême de l’Association qui en définit la politique générale et fixe les grandes orientations. Elle tient une AGO une fois par semestre (juin et mi-novembre).'
    },
    {
      title: 'Bureau Exécutif',
      text: 'C’est l’organe d’exécution des décisions de l’Assemblée Générale. La Présidente est élue tandis que les autres membres de son bureau sont nommés par ses soins.'
    },
    {
      title: 'Comité d’Orientation Scientifique (COS)',
      text: 'C’est un organe consultatif dont les membres sont désignés par la Présidente de l’AFEMC-CI en fonction de leurs compétences.'
    },
    {
      title: 'Secrétariats de Sections (SS)',
      text: 'Représentations de l’Association dans les institutions universitaires, les grandes écoles et les centres de recherche.'
    },
    {
      title: 'Points Focaux (PF)',
      text: 'Démembrements des SS au sein des UFR ou des Départements.'
    },
    {
      title: 'Commissariat aux Comptes (CC)',
      text: 'Organe de contrôle qui s’assure de la régularité des dépenses et de la déclaration de toutes les entrées financières.'
    }
  ]
}

export default {
  name: 'AdminStructurePage',
  layout: 'admin',
  data () {
    return {
      saving: false,
      form: JSON.parse(JSON.stringify(DEFAULT_STRUCTURE)),
      status: { type: 'success', message: '' }
    }
  },
  head () {
    return {
      title: 'Admin Structure - AFEMC-CI'
    }
  },
  async mounted () {
    try {
      const remote = await this.$supabase.getSection('structure_content')
      if (remote && remote.intro && Array.isArray(remote.organs)) {
        this.form = remote
      }
    } catch (e) {
      // fallback local
    }
  },
  methods: {
    addOrgan () {
      this.form.organs.push({ title: '', text: '' })
    },
    removeOrgan (index) {
      this.form.organs.splice(index, 1)
    },
    async save () {
      this.saving = true
      try {
        await this.$supabase.saveSection('structure_content', this.form)
        this.status = { type: 'success', message: 'Page Structure enregistrée avec succès.' }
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
.page-banner {
  background-color: #02063F;
}
</style>
