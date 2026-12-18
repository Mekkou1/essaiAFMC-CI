<template>
  <div class="container py-5 text-center">
    <p>Redirection vers le tableau de bord...</p>
  </div>
</template>

<script>
export default {
  name: 'AdminIndexRedirect',
  layout: 'admin',
  mounted () {
    const base = (this.$config && this.$config.adminBase) || '/espace-gestion-afemc'
    this.$router.replace(`${base}/dashboard`)
  }
}
</script>
