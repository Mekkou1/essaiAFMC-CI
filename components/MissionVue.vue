<template>
  <div>
    <!-- Missions Section -->
    <section id="missions" class="py-5">
      <div class="container">
        <div class="row mt-4">
          <div class="col-md-12">
            <div class="mission-details d-flex align-items-start">
              <div class="mission-text">
                <p class="mission-description">
                  {{ title }}
                </p>
                <ul class="mission-list">
                  <li v-for="(item, idx) in missions" :key="idx">
                    {{ item }}
                  </li>
                </ul>
                <p class="mission-description mt-4">
                  {{ additionalInfo }}
                </p>
              </div>
              <div class="mission-image">
                <img :src="imageUrl" :alt="imageAlt" class="img-fluid rounded-circle">
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<script>
import { missionData } from '~/assets/data/missionsData.js'

export default {
  data () {
    return {
      title: missionData.title,
      missions: missionData.missions.slice(),
      additionalInfo: missionData.additionalInfo,
      imageUrl: '/images/missions.png',
      imageAlt: missionData.imageAlt
    }
  },
  async mounted () {
    if (!this.$supabase || !this.$supabase.isConfigured) { return }
    const remote = await this.$supabase.getSection('missions')
    if (remote) {
      this.title = remote.title || this.title
      if (Array.isArray(remote.missions) && remote.missions.length > 0) {
        this.missions = remote.missions
      }
      this.additionalInfo = remote.additionalInfo || this.additionalInfo
      this.imageUrl = remote.imageUrl || this.imageUrl
      this.imageAlt = remote.imageAlt || this.imageAlt
    }
  }
}
</script>

<style scoped>
#missions {
  background: transparent;
  padding: 50px 0;
}

#missions h2 {
  margin-bottom: 30px;
}

.mission-details {
  padding: 20px;
  background: #ffffff;
  border-radius: 8px;
  box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
  display: flex;
  align-items: flex-start;
}

.mission-text {
  flex: 1;
  margin-right: 20px;
}

.mission-description {
  font-size: 1.1rem;
  color: #343a40;
}

.mission-list {
  list-style-type: disc;
  padding-left: 20px;
  margin-top: 10px;
}

.mission-list li {
  margin-bottom: 10px;
  color: #6c757d;
}

.mission-image {
  flex-shrink: 0;
  width: 200px; /* Ajustez la taille selon vos besoins */
  height: 200px; /* Ajustez la taille selon vos besoins */
  border: 5px solid #FB0683; /* Couleur et épaisseur de la bordure */
  border-radius: 50%;
  overflow: hidden;
}

.mission-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.mt-4 {
  margin-top: 1.5rem;
}

/* Media query pour cacher l'image sur les petits écrans */
@media (max-width: 767px) {
  .mission-image {
    display: none;
  }
}
</style>
