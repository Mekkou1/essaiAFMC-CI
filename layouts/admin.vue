<template>
  <div class="admin-layout">
    <AppHeader />
    <div v-if="isPreviewMode" class="alert alert-warning text-center rounded-0 mb-0 py-2 small">
      <strong>Mode aperçu local :</strong> Supabase n’est pas encore configuré (<code>.env</code> manquant).
      Vous pouvez parcourir toute l’interface, mais les sauvegardes nécessitent vos clés Supabase.
    </div>
    <main class="admin-main">
      <Nuxt />
    </main>
  </div>
</template>

<script>
import AppHeader from '~/components/comon/AppHeader.vue'

export default {
  name: 'AdminLayout',
  components: {
    AppHeader
  },
  middleware: 'auth-admin',
  data () {
    return {
      isPreviewMode: false
    }
  },
  head () {
    return {
      meta: [
        { hid: 'robots', name: 'robots', content: 'noindex, nofollow' }
      ]
    }
  },
  mounted () {
    if (!this.$supabase || !this.$supabase.isConfigured) {
      this.isPreviewMode = window.sessionStorage.getItem('afemci_local_preview') === '1'
    }
  }
}
</script>

<style scoped>
.admin-layout {
  min-height: 100vh;
  background-color: #f4f6fb;
}
.admin-main {
  padding-bottom: 60px;
}
</style>
