<template>
  <div>
    <MarqueeVue />
    <div class="py-3 text-white" style="background: #02063F; margin: 0; padding: 0; overflow-x: hidden;">
      <div class="container">
        <div class="row">
          <div class="col-md-4 text-center">
            <h1 style="background-color:transparent; border: none; color: white; font-size: 55px; font-weight: bold;" />

            <img src="/images/logo-AFEM-CI2.png" class="logo-img blink-animation" alt="Logo AFEMC-CI">
            <p class="mt-2">
              Visites : <span id="counter">{{ visitCount }}</span>
            </p>
          </div>
          <div class="col-md-4 text-center text-white mt-3">
            <div class="d-flex align-items-center mb-3" style="text-align: left;">
              <img src="/images/Localisation.png" class="fas fa-map-marker-alt mr-3" alt="Adresse">
              <p class="mb-0" style="font-size: 20px;">
                Siège: {{ contactInfo.address }}
              </p>
            </div>
            <div class="d-flex align-items-center mb-3">
              <img src="/images/mail.png" class="fas fa-envelope mr-3" alt="E-mail">
              <p class="mb-0">
                <a :href="'mailto:' + contactInfo.email" class="text-white text-decoration-none">{{ contactInfo.email }}</a>
              </p>
            </div>
            <div class="d-flex align-items-center mb-3">
              <img src="/images/telephone.png" class="fas fa-phone mr-3" alt="Téléphone">
              <p class="mb-0">
                {{ contactInfo.phones }}
              </p>
            </div>
          </div>
          <div class="col-md-4 text-center text-white">
            <h2 style="background: transparent; border: none; font-size: 35px;">
              Contactez-nous
            </h2>
            <p v-if="footerStatus.message" :class="['small', footerStatus.type === 'success' ? 'text-warning' : 'text-danger']">
              {{ footerStatus.message }}
            </p>
            <form @submit.prevent="sendFooterMessage">
              <div class="form-group mb-3">
                <input
                  id="footer-nom"
                  v-model.trim="footerForm.nom"
                  type="text"
                  placeholder="Entrez votre nom complet*"
                  class="form-control custom-input"
                  required
                >
              </div>
              <div class="form-group mb-3">
                <input
                  id="footer-email"
                  v-model.trim="footerForm.email"
                  type="email"
                  placeholder="Entrez votre mail*"
                  class="form-control custom-input"
                  required
                >
              </div>
              <div class="form-group mb-3">
                <textarea
                  id="footer-message"
                  v-model.trim="footerForm.message"
                  placeholder="Ecrivez votre message*"
                  class="form-control custom-input"
                  rows="3"
                  required
                />
              </div>
              <button type="submit" class="btn btn-primary" style="background: none; border-radius: 20%; border-color: white;" :disabled="footerSending">
                {{ footerSending ? '...' : 'Envoyer' }}
              </button>
            </form>
          </div>
        </div>
      </div>
      <div class="py-3 text-white" style="background: #02063F; margin: 0; padding: 0;">
        <div class="container">
          <div class="row">
            <div class="col-md-12 text-center">
              <div class="social-icons d-flex justify-content-center mb-3">
                <a :href="contactInfo.facebook || 'https://www.afemc-ci.com'" target="_blank" rel="noopener" class="social-icon">
                  <img src="/images/facebook.png" class="fab fa-facebook-f" alt="facebook" style="width: 40px; height: 40px;">
                </a>
                <a :href="contactInfo.instagram || 'https://www.afemc-ci.com'" target="_blank" rel="noopener" class="social-icon">
                  <img src="/images/instag.png" class="fab fa-instagram" alt="instagram" style="width: 40px; height: 40px;">
                </a>
                <a :href="contactInfo.linkedin || 'https://www.afemc-ci.com'" target="_blank" rel="noopener" class="social-icon">
                  <img src="/images/linkdin.png" class="fab fa-linkedin-in" alt="linkedin" style="width: 40px; height: 40px;">
                </a>
              </div>
              <p>© 2024-{{ new Date().getFullYear() }} AFEMC-CI. Tous droits réservés. | <a href="https://www.afemc-ci.com" class="text-white">www.afemc-ci.com</a> | Réalisé par: <a href="https://www.facebook.com/levelprod001?mibextid=LQQJ4d" rel="noopener" target="_blank">Levelprod</a> / Développé par: <a href="https://www.facebook.com/profile.php?id=61565538052691&mibextid=ZbWKwL" rel="noopener" target="_blank">TechArtisan</a></p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'AppFooter',
  data () {
    return {
      visitCount: 0,
      contactInfo: {
        address: 'Ecole Normale Supérieure d\'Abidjan',
        email: 'afemcci@gmail.com',
        phones: '0778094874 / 0789790600',
        facebook: '',
        instagram: '',
        linkedin: ''
      },
      footerForm: { nom: '', email: '', message: '' },
      footerSending: false,
      footerStatus: { type: 'success', message: '' }
    }
  },
  async mounted () {
    // Récupérer le nombre de visites du localStorage
    const visits = localStorage.getItem('visitCount')
    if (visits) {
      this.visitCount = parseInt(visits)
    }

    // Incrémenter le nombre de visites
    this.visitCount++

    // Stocker le nombre de visites dans le localStorage
    localStorage.setItem('visitCount', this.visitCount)

    if (this.$supabase && this.$supabase.isConfigured) {
      const remote = await this.$supabase.getSection('contact_info')
      if (remote) {
        this.contactInfo = Object.assign({}, this.contactInfo, remote)
      }
    }
  },
  methods: {
    async sendFooterMessage () {
      if (!this.$supabase || !this.$supabase.isConfigured) {
        this.footerStatus = { type: 'danger', message: 'Écrivez-nous à ' + this.contactInfo.email }
        return
      }
      this.footerSending = true
      this.footerStatus = { type: 'info', message: '' }
      try {
        await this.$supabase.insert('contact_messages', {
          nom: this.footerForm.nom,
          prenom: '',
          email: this.footerForm.email,
          telephone: '',
          objet: 'Message depuis le pied de page',
          message: this.footerForm.message
        })
        this.footerForm = { nom: '', email: '', message: '' }
        this.footerStatus = { type: 'success', message: 'Message envoyé avec succès !' }
      } catch (e) {
        this.footerStatus = { type: 'danger', message: 'Erreur d\'envoi. Réessayez plus tard.' }
      } finally {
        this.footerSending = false
      }
    }
  }
}
</script>

<style scoped>
.footer-title {
  font-size: 1.5rem;
}

.footer-visits {
  font-size: 1rem;
}

.footer-copy {
  font-size: 1rem;
}

.logo-img {
  width: 200px;
  display: block;
  margin: 0 auto;
}

.form-group {
  align-items: center;
  color: white;
}

.custom-input {
  background-color: white;
  color: #02063F;
  border: 1px solid white;
}

.d-flex {
  display: flex;
  align-items: center;
}

.mr-3 {
  margin-right: 1rem;
}

.mt-2 {
  margin-top: 10px;
}

.mb-3 {
  margin-bottom: 1rem;
}

.social-icons {
  display: flex;
  justify-content: center;
}

.social-icon {
  margin-left: 10px;
}

@media (max-width: 768px) {
  .footer-title {
    font-size: 1.2rem;
  }

  .footer-visits,
  .footer-copy {
    font-size: 0.9rem;
  }

  .logo-img {
    width: 100px;
  }

  .social-icons {
    justify-content: center;
  }

  .col-md-4 {
    text-align: center;
  }
}

@media (max-width: 576px) {
  .footer-title {
    font-size: 1rem;
  }

  .footer-visits,
  .footer-copy {
    font-size: 0.8rem;
  }

  .logo-img {
    width: 80px;
  }

  .social-icons {
    justify-content: center;
  }

  .col-md-4 {
    text-align: center;
  }
}

.container {
  position: relative;
}
</style>
