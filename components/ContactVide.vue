<template>
  <div class="contact-page">
    <div class="container">
      <div class="row">
        <!-- Formulaire de contact à gauche -->
        <div class="col-md-6">
          <h1 class="main-heading" style="color: black; font-size: 32px; font-weight: bold;background: none;border: none;">
            Avez-vous une préoccupation ?
          </h1>
          <p style="color: black; font-size: 18px; margin-bottom: 30px;">
            Contactez-nous par e-mail en remplissant le formulaire ci-dessous :
          </p>

          <div v-if="status.message" :class="['alert', 'alert-' + status.type, 'small']">
            {{ status.message }}
          </div>

          <form @submit.prevent="submitContact">
            <div class="form-group">
              <label for="nom">Nom*</label>
              <input id="nom" v-model.trim="form.nom" type="text" class="form-control" required>
            </div>
            <div class="form-group">
              <label for="prenom">Prénom*</label>
              <input id="prenom" v-model.trim="form.prenom" type="text" class="form-control" required>
            </div>
            <div class="form-group">
              <label for="email">Email*</label>
              <input id="email" v-model.trim="form.email" type="email" class="form-control" required>
            </div>
            <div class="form-group">
              <label for="telephone">Téléphone</label>
              <input id="telephone" v-model.trim="form.telephone" type="tel" class="form-control">
            </div>
            <div class="form-group">
              <label for="objet">Objet*</label>
              <input id="objet" v-model.trim="form.objet" type="text" class="form-control" required>
            </div>
            <div class="form-group">
              <label for="message">Votre message*</label>
              <textarea id="message" v-model.trim="form.message" class="form-control" rows="5" required />
            </div>
            <div class="form-group form-check">
              <input id="consent" v-model="form.consent" type="checkbox" class="form-check-input" required>
              <label class="form-check-label" for="consent">J’accepte que l’association AFEMC-CI collecte et utilise les données personnelles que je renseigne dans ce formulaire afin de répondre à ma demande, conformément à sa politique de confidentialité.</label>
            </div>
            <div class="text-right">
              <button type="submit" class="btn btn-primary" :disabled="sending">
                {{ sending ? 'Envoi en cours...' : 'Envoyer' }}
              </button>
            </div>
          </form>
        </div>

        <!-- Photos à droite -->
        <div class="col-md-6 photo-container">
          <div class="photo-stack">
            <img src="/images/contactimg2.jpg" alt="Contact AFEMC-CI" class="photo-middle">
          </div>
          <div class="thank-you-container">
            <img src="/images/merci.jpg" alt="Merci de contacter l'AFEMC-CI" class="photo">
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
<script>
import { buildSeoHead } from '~/utils/seo'

export default {
  name: 'ContactVide',
  data () {
    return {
      sending: false,
      status: { type: 'success', message: '' },
      form: {
        nom: '',
        prenom: '',
        email: '',
        telephone: '',
        objet: '',
        message: '',
        consent: false
      }
    }
  },
  head () {
    return buildSeoHead({
      title: 'Contact',
      description: 'Contactez l\'Association des Femmes Chercheures et Enseignantes Chercheures de Côte d\'Ivoire (AFEMC-CI).',
      path: '/contact'
    })
  },
  methods: {
    async submitContact () {
      if (!this.$supabase || !this.$supabase.isConfigured) {
        this.status = {
          type: 'warning',
          message: 'Le formulaire est temporairement indisponible. Merci de nous écrire à afemcci@gmail.com.'
        }
        return
      }
      this.sending = true
      this.status = { type: 'info', message: '' }
      try {
        await this.$supabase.insert('contact_messages', {
          nom: this.form.nom,
          prenom: this.form.prenom,
          email: this.form.email,
          telephone: this.form.telephone,
          objet: this.form.objet,
          message: this.form.message
        })
        this.status = {
          type: 'success',
          message: 'Merci ! Votre message a bien été envoyé à l’AFEMC-CI.'
        }
        this.form = { nom: '', prenom: '', email: '', telephone: '', objet: '', message: '', consent: false }
      } catch (err) {
        this.status = {
          type: 'danger',
          message: 'Erreur lors de l’envoi. Merci de réessayer ou d’écrire à afemcci@gmail.com.'
        }
      } finally {
        this.sending = false
      }
    }
  }
}
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Pacifico&display=swap');

.contact-page {
  padding: 50px 0;
}

.contact-form {
  background-color: #fff;
  padding: 20px;
  border-radius: 8px;
  box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
}

.contact-form h2 {
  margin-bottom: 20px;
}

.contact-form .form-group {
  margin-bottom: 15px;
}

.contact-form .form-group label {
  font-weight: bold;
}

.contact-form .form-group input,
.contact-form .form-group textarea {
  border: 1px solid #ced4da;
  border-radius: 4px;
  padding: 10px;
  width: 100%;
}

.contact-form .btn-primary {
  background-color: #007bff;
  border: none;
  padding: 10px 20px;
  color: #fff;
  border-radius: 4px;
}

.photo-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  margin-top: 20px;
}

.photo-stack {
  position: relative;
  width: 100%;
  max-width: 350px;
}

.photo-stack img {
  width: 100%;
  display: block;
}

.photo-middle {
  position: absolute;
  top: 20px;
  left: 0px;
  width: 100%;
  border-radius: 10%;
  z-index: 2;
}

.thank-you-container {
  text-align: center;
  margin-top: 200px;
}
.photo{
  margin-top: 35px;
}
/* Media query pour les petits écrans */
@media (max-width: 768px) {
  .photo-stack img {
    margin-right: auto;
    margin-left: auto;
    display: block;
  }

  .photo-container {
    margin-left: 0; /* Réduire la marge à gauche pour centrer la photo */
  }
  .photo-middle{
    margin-left: 0;
  }
}
</style>
