const rawAdminPath = (process.env.ADMIN_PATH || 'espace-gestion-afemc').trim().replace(/^\/+|\/+$/g, '')
const ADMIN_BASE = `/${rawAdminPath}`

export default {
  target: 'static',

  // Variables publiques (sécurisées côté Supabase par RLS)
  publicRuntimeConfig: {
    supabaseUrl: process.env.SUPABASE_URL || '',
    supabaseAnonKey: process.env.SUPABASE_ANON_KEY || '',
    supabaseMediaBucket: process.env.SUPABASE_MEDIA_BUCKET || 'media',
    adminBase: ADMIN_BASE
  },

  // Remplace automatiquement /admin/* par /<ADMIN_PATH>/* (aucune route /admin exposée)
  router: {
    extendRoutes (routes) {
      routes.forEach((route) => {
        if (route.path === '/admin' || route.path.startsWith('/admin/')) {
          route.path = ADMIN_BASE + route.path.slice('/admin'.length)
          if (route.name) {
            route.name = route.name.replace(/^admin/, 'portal')
          }
        }
      })
    }
  },

  // Global page headers: https://go.nuxtjs.dev/config-head
  head: {
    title: 'AFEMC-CI - Association des Femmes Chercheures de Côte d\'Ivoire',
    htmlAttrs: {
      lang: 'fr'
    },
    meta: [
      { charset: 'utf-8' },
      { name: 'viewport', content: 'width=device-width, initial-scale=1' },
      {
        hid: 'description',
        name: 'description',
        content: 'Site officiel de l\'Association des Femmes Chercheures et Enseignantes Chercheures de Côte d\'Ivoire (AFEMC-CI). Recherche scientifique, enseignement supérieur, promotion professionnelle et projets en faveur des femmes.'
      },
      { name: 'format-detection', content: 'telephone=no' },
      { hid: 'og:type', property: 'og:type', content: 'website' },
      { hid: 'og:locale', property: 'og:locale', content: 'fr_CI' },
      { hid: 'og:site_name', property: 'og:site_name', content: 'AFEMC-CI' },
      { hid: 'og:image', property: 'og:image', content: 'https://www.afemc-ci.com/images/logo-AFEM-CI2.png' },
      { hid: 'twitter:card', name: 'twitter:card', content: 'summary_large_image' },
      { hid: 'twitter:image', name: 'twitter:image', content: 'https://www.afemc-ci.com/images/logo-AFEM-CI2.png' }
    ],
    link: [
      {
        rel: 'icon',
        type: 'image/x-icon',
        href: '/favicon.ico'
      },
      {
        rel: 'stylesheet',
        href: '/css/bootstrap.min.css'
      },
      {
        rel: 'stylesheet',
        href: '/css/custom.css'
      }
    ],
    script: [
      {
        src: '/js/bootstrap.bundle.min.js',
        type: 'text/javascript'
      }
    ]
  },

  // Global CSS: https://go.nuxtjs.dev/config-css
  css: [
    'animate.css/animate.min.css',
    'bootstrap-icons/font/bootstrap-icons.css'
  ],

  // Plugins to run before rendering page: https://go.nuxtjs.dev/config-plugins
  plugins: [
    '~/plugins/directives.js',
    '~/plugins/supabase.js'
  ],

  // Auto import components: https://go.nuxtjs.dev/config-components
  components: true,

  // Modules for dev and build (recommended): https://go.nuxtjs.dev/config-modules
  buildModules: [
    '@nuxtjs/eslint-module'
  ],

  // Modules: https://go.nuxtjs.dev/config-modules
  modules: [
    '@nuxtjs/axios',
    '@nuxt/content'
  ],

  // Axios module configuration
  axios: {
    baseURL: '/'
  },

  // Content module configuration
  content: {},

  // Génération statique compatible Netlify (fallback SPA pour les routes dynamiques)
  generate: {
    fallback: 'index.html',
    exclude: [/^\/admin(\/|$)/]
  },

  // Build Configuration
  build: {}
}
