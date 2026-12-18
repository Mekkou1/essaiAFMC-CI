<template>
  <div class="login-wrapper d-flex align-items-center justify-content-center">
    <div class="card shadow-lg border-0 login-card">
      <div class="card-body p-4 p-md-5">
        <div class="text-center mb-4">
          <img src="/images/logo-AFEM-CI2.png" alt="Logo AFEMC-CI" class="login-logo mb-3">
          <h1 class="h4 fw-bold" style="color: #02063F;">
            Administration AFEMC-CI
          </h1>
          <p class="text-muted small mb-0">
            Connectez-vous pour gérer le contenu de www.afemc-ci.com
          </p>
        </div>

        <div v-if="!isConfigured" class="alert alert-warning small">
          <strong>Configuration requise :</strong> les variables d’environnement
          <code>SUPABASE_URL</code> et <code>SUPABASE_ANON_KEY</code> ne sont pas encore définies sur Netlify (ou dans votre fichier <code>.env</code> local).
          Consultez <code>CONFIGURATION_PRODUCTION.txt</code> pour terminer la mise en ligne.
          <div v-if="canUseLocalPreview" class="mt-3">
            <button type="button" class="btn btn-sm btn-dark w-100" @click="enterLocalPreview">
              Ouvrir l’admin en mode aperçu local (localhost)
            </button>
          </div>
        </div>

        <div v-if="errorMessage" class="alert alert-danger small">
          {{ errorMessage }}
        </div>

        <form @submit.prevent="handleLogin">
          <div class="mb-3">
            <label for="admin-email" class="form-label fw-semibold">Adresse e-mail</label>
            <input
              id="admin-email"
              v-model.trim="email"
              type="email"
              class="form-control"
              placeholder="admin@afemc-ci.com"
              autocomplete="username"
              required
            >
          </div>
          <div class="mb-4">
            <label for="admin-password" class="form-label fw-semibold">Mot de passe</label>
            <input
              id="admin-password"
              v-model="password"
              type="password"
              class="form-control"
              placeholder="••••••••"
              autocomplete="current-password"
              required
            >
          </div>
          <button
            type="submit"
            class="btn w-100 text-white fw-bold"
            style="background-color: #FB0683;"
            :disabled="loading || !isConfigured"
          >
            {{ loading ? 'Connexion en cours...' : 'Se connecter' }}
          </button>
        </form>

        <div class="text-center mt-4">
          <NuxtLink to="/" class="text-decoration-none small" style="color: #02063F;">
            ← Retour au site public
          </NuxtLink>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'AdminLoginPage',
  layout: 'default',
  data () {
    return {
      email: '',
      password: '',
      loading: false,
      errorMessage: '',
      isLocalhost: false
    }
  },
  head () {
    return {
      title: 'Connexion Administration - AFEMC-CI',
      meta: [
        { hid: 'robots', name: 'robots', content: 'noindex, nofollow' }
      ]
    }
  },
  computed: {
    adminBase () {
      return (this.$config && this.$config.adminBase) || '/espace-gestion-afemc'
    },
    isConfigured () {
      return Boolean(this.$supabase && this.$supabase.isConfigured)
    },
    canUseLocalPreview () {
      return !this.isConfigured && this.isLocalhost
    }
  },
  async mounted () {
    const host = window.location.hostname
    this.isLocalhost = host === 'localhost' || host === '127.0.0.1'
    if (this.isConfigured) {
      const session = await this.$supabase.getSession()
      if (session) {
        this.$router.replace(`${this.adminBase}/dashboard`)
      }
    }
  },
  methods: {
    enterLocalPreview () {
      if (this.isLocalhost) {
        window.sessionStorage.setItem('afemci_local_preview', '1')
        this.$router.push(`${this.adminBase}/dashboard`)
      }
    },
    async handleLogin () {
      this.errorMessage = ''
      if (!this.isConfigured) {
        this.errorMessage = 'Supabase n\'est pas encore configuré.'
        return
      }
      this.loading = true
      try {
        await this.$supabase.signIn(this.email, this.password)
        const target = this.$route.query.redirect
        if (target && typeof target === 'string' && target.startsWith(`${this.adminBase}/`)) {
          this.$router.replace(target)
        } else {
          this.$router.replace(`${this.adminBase}/dashboard`)
        }
      } catch (err) {
        this.errorMessage = err.message || 'Identifiants invalides. Vérifiez votre e-mail et votre mot de passe.'
      } finally {
        this.loading = false
      }
    }
  }
}
</script>

<style scoped>
.login-wrapper {
  min-height: 75vh;
  padding: 2rem 1rem;
  background: linear-gradient(135deg, #02063F 0%, #1a206b 100%);
}
.login-card {
  width: 100%;
  max-width: 440px;
  border-radius: 16px;
}
.login-logo {
  max-height: 90px;
  width: auto;
}
</style>
