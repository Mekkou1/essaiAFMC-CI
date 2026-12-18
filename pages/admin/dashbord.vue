<template>
  <div class="container py-5 text-center">
    <p>Redirection vers le tableau de bord...</p>
  </div>
</template>

<script>
export default {
  name: 'AdminDashbordRedirect',
  layout: 'admin',
  mounted () {
    this.$router.replace('/admin/dashboard')
  }
}
</script>
