<template>
  <div class="sticky-top">
    <nav class="navbar navbar-expand-lg navbar-dark shadow" style="background-color: #02063F;">
      <div class="container">
        <NuxtLink to="/admin/dashboard" class="navbar-brand d-flex align-items-center gap-2">
          <img src="/images/logo-AFEM-CI2.png" alt="AFEMC-CI" style="height: 36px; width: auto;">
          <span class="fw-bold">Admin AFEMC-CI</span>
        </NuxtLink>
        <button
          class="navbar-toggler"
          type="button"
          aria-controls="adminNavbar"
          aria-label="Toggle navigation"
          @click="toggleMenu"
        >
          <span class="navbar-toggler-icon" />
        </button>
        <div id="adminNavbar" class="collapse navbar-collapse" :class="{ show: isMenuOpen }">
          <ul class="navbar-nav ms-auto mb-2 mb-lg-0 align-items-lg-center">
            <li class="nav-item">
              <NuxtLink to="/admin/dashboard" class="nav-link" exact-active-class="active-link" @click.native="closeMenu">
                Accueil
              </NuxtLink>
            </li>
            <li class="nav-item">
              <NuxtLink to="/admin/about" class="nav-link" exact-active-class="active-link" @click.native="closeMenu">
                Présentation
              </NuxtLink>
            </li>
            <li class="nav-item">
              <NuxtLink to="/admin/organigramme" class="nav-link" exact-active-class="active-link" @click.native="closeMenu">
                Organigramme
              </NuxtLink>
            </li>
            <li class="nav-item">
              <NuxtLink to="/admin/structure" class="nav-link" exact-active-class="active-link" @click.native="closeMenu">
                Structure
              </NuxtLink>
            </li>
            <li class="nav-item">
              <NuxtLink to="/admin/phototheque" class="nav-link" exact-active-class="active-link" @click.native="closeMenu">
                Photothèque
              </NuxtLink>
            </li>
            <li class="nav-item">
              <NuxtLink to="/admin/videotheque" class="nav-link" exact-active-class="active-link" @click.native="closeMenu">
                Vidéothèque
              </NuxtLink>
            </li>
            <li class="nav-item">
              <NuxtLink to="/admin/contact" class="nav-link" exact-active-class="active-link" @click.native="closeMenu">
                Contact
              </NuxtLink>
            </li>
            <li class="nav-item ms-lg-2">
              <a href="/" target="_blank" rel="noopener" class="btn btn-outline-light btn-sm">
                Voir le site
              </a>
            </li>
            <li class="nav-item ms-lg-2 mt-2 mt-lg-0">
              <button class="btn btn-sm logout-button" :disabled="loggingOut" @click="logout">
                {{ loggingOut ? 'Sortie...' : 'Déconnexion' }}
              </button>
            </li>
          </ul>
        </div>
      </div>
    </nav>
  </div>
</template>

<script>
export default {
  name: 'AdminAppHeader',
  data () {
    return {
      isMenuOpen: false,
      loggingOut: false
    }
  },
  methods: {
    toggleMenu () {
      this.isMenuOpen = !this.isMenuOpen
    },
    closeMenu () {
      this.isMenuOpen = false
    },
    async logout () {
      this.loggingOut = true
      try {
        if (process.client) {
          window.sessionStorage.removeItem('afemci_local_preview')
        }
        await this.$supabase.signOut()
      } finally {
        this.loggingOut = false
        this.$router.push('/admin/login')
      }
    }
  }
}
</script>

<style scoped>
.nav-link {
  color: rgba(255, 255, 255, 0.85) !important;
  font-weight: 500;
}
.nav-link:hover,
.active-link {
  color: #FB0683 !important;
  font-weight: 700;
}
.logout-button {
  background-color: #FB0683;
  color: #ffffff;
  border: none;
  font-weight: 600;
}
.logout-button:hover {
  background-color: #d90570;
  color: #ffffff;
}
</style>
