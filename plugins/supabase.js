// Client léger Supabase (REST v1 + Auth v1 + Storage v1) sans dépendance lourde
// Compatible Nuxt 2 / Webpack 4 / Netlify (aucune clé service_role exposée)

const SESSION_KEY = 'afemci_supabase_session'

function readStoredSession () {
  if (!process.client) { return null }
  try {
    const raw = window.localStorage.getItem(SESSION_KEY)
    return raw ? JSON.parse(raw) : null
  } catch (e) {
    return null
  }
}

function writeStoredSession (session) {
  if (!process.client) { return }
  try {
    if (session) {
      window.localStorage.setItem(SESSION_KEY, JSON.stringify(session))
    } else {
      window.localStorage.removeItem(SESSION_KEY)
    }
  } catch (e) {
    // ignore storage quota errors
  }
}

function parseErrorMessage (body, fallback) {
  if (!body) { return fallback }
  return body.error_description || body.msg || body.message || body.hint || fallback
}

function createSupabaseClient ({ url, anonKey, mediaBucket }) {
  const baseUrl = (url || '').replace(/\/+$/, '')
  const bucket = mediaBucket || 'media'
  const isConfigured = Boolean(baseUrl && anonKey && !baseUrl.includes('votre-projet'))

  const isLegacyJwt = Boolean(anonKey && anonKey.startsWith('eyJ'))

  async function request (path, options, useAuth) {
    if (!isConfigured) {
      throw new Error('Supabase n\'est pas encore configuré (variables SUPABASE_URL et SUPABASE_ANON_KEY manquantes).')
    }
    const opts = options || {}
    const headers = Object.assign({
      apikey: anonKey
    }, opts.headers || {})

    if (useAuth !== false) {
      const session = await getValidSession()
      if (session && session.access_token) {
        headers.Authorization = 'Bearer ' + session.access_token
      } else if (!headers.Authorization && isLegacyJwt) {
        headers.Authorization = 'Bearer ' + anonKey
      }
    } else if (!headers.Authorization && isLegacyJwt) {
      headers.Authorization = 'Bearer ' + anonKey
    }

    const res = await fetch(baseUrl + path, Object.assign({}, opts, { headers }))
    const text = await res.text()
    let data = null
    if (text) {
      try {
        data = JSON.parse(text)
      } catch (e) {
        data = text
      }
    }
    if (!res.ok) {
      const err = new Error(parseErrorMessage(data, 'Erreur serveur (' + res.status + ')'))
      err.status = res.status
      err.data = data
      throw err
    }
    return data
  }

  async function refreshSession (refreshToken) {
    const res = await fetch(baseUrl + '/auth/v1/token?grant_type=refresh_token', {
      method: 'POST',
      headers: {
        apikey: anonKey,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ refresh_token: refreshToken })
    })
    if (!res.ok) {
      writeStoredSession(null)
      return null
    }
    const data = await res.json()
    const session = {
      access_token: data.access_token,
      refresh_token: data.refresh_token,
      expires_at: Date.now() + ((data.expires_in || 3600) * 1000) - 30000,
      user: data.user || null
    }
    writeStoredSession(session)
    return session
  }

  async function getValidSession () {
    const session = readStoredSession()
    if (!session || !session.access_token) { return null }
    if (session.expires_at && Date.now() >= session.expires_at) {
      if (session.refresh_token) {
        try {
          return await refreshSession(session.refresh_token)
        } catch (e) {
          writeStoredSession(null)
          return null
        }
      }
      writeStoredSession(null)
      return null
    }
    return session
  }

  return {
    isConfigured,
    baseUrl,
    mediaBucket: bucket,

    getSession () {
      return getValidSession()
    },

    async getUser () {
      if (!isConfigured) { return null }
      const session = await getValidSession()
      if (!session) { return null }
      try {
        const user = await request('/auth/v1/user', { method: 'GET' }, true)
        return user
      } catch (e) {
        if (e.status === 401 || e.status === 403) {
          writeStoredSession(null)
        }
        return null
      }
    },

    async signIn (email, password) {
      const data = await request('/auth/v1/token?grant_type=password', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email, password })
      }, false)

      const session = {
        access_token: data.access_token,
        refresh_token: data.refresh_token,
        expires_at: Date.now() + ((data.expires_in || 3600) * 1000) - 30000,
        user: data.user || null
      }
      writeStoredSession(session)
      return session
    },

    async signOut () {
      const session = readStoredSession()
      if (isConfigured && session && session.access_token) {
        try {
          await fetch(baseUrl + '/auth/v1/logout', {
            method: 'POST',
            headers: {
              apikey: anonKey,
              Authorization: 'Bearer ' + session.access_token
            }
          })
        } catch (e) {
          // ignore network error on logout
        }
      }
      writeStoredSession(null)
    },

    // Lecture publique ou authentifiée : GET /rest/v1/<table>?<query>
    select (table, query) {
      const q = query ? ('?' + query) : '?select=*'
      return request('/rest/v1/' + table + q, {
        method: 'GET'
      }, true)
    },

    // Insertion : POST /rest/v1/<table>
    insert (table, payload) {
      return request('/rest/v1/' + table, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Prefer: 'return=representation'
        },
        body: JSON.stringify(payload)
      }, true)
    },

    // Upsert : POST /rest/v1/<table>?on_conflict=<col>
    upsert (table, payload, onConflict) {
      const query = onConflict ? ('?on_conflict=' + encodeURIComponent(onConflict)) : ''
      return request('/rest/v1/' + table + query, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Prefer: 'resolution=merge-duplicates,return=representation'
        },
        body: JSON.stringify(payload)
      }, true)
    },

    // Mise à jour : PATCH /rest/v1/<table>?<filter>
    update (table, filter, payload) {
      return request('/rest/v1/' + table + '?' + filter, {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          Prefer: 'return=representation'
        },
        body: JSON.stringify(payload)
      }, true)
    },

    // Suppression : DELETE /rest/v1/<table>?<filter>
    remove (table, filter) {
      return request('/rest/v1/' + table + '?' + filter, {
        method: 'DELETE',
        headers: { Prefer: 'return=minimal' }
      }, true)
    },

    // Lecture d'une section clé/valeur JSONB (retourne null si absent/non configuré)
    async getSection (key) {
      if (!isConfigured) { return null }
      try {
        const rows = await this.select('site_sections', 'key=eq.' + encodeURIComponent(key) + '&select=data')
        return (rows && rows.length > 0) ? rows[0].data : null
      } catch (e) {
        return null
      }
    },

    // Sauvegarde d'une section clé/valeur JSONB
    saveSection (key, data) {
      return this.upsert('site_sections', {
        key,
        data,
        updated_at: new Date().toISOString()
      }, 'key')
    },

    // Upload d'une image vers Supabase Storage (bucket public "media")
    async uploadImage (file, folder) {
      if (!file) { throw new Error('Aucun fichier sélectionné.') }
      const allowed = ['image/jpeg', 'image/png', 'image/webp', 'image/gif']
      if (!allowed.includes(file.type)) {
        throw new Error('Format non autorisé. Utilisez JPG, PNG, WebP ou GIF.')
      }
      const maxSize = 5 * 1024 * 1024 // 5 Mo
      if (file.size > maxSize) {
        throw new Error('Image trop volumineuse (maximum 5 Mo).')
      }
      const safeName = file.name.toLowerCase().replace(/[^a-z0-9._-]/g, '-')
      const objectPath = (folder ? folder + '/' : '') + Date.now() + '-' + safeName
      await request('/storage/v1/object/' + bucket + '/' + objectPath, {
        method: 'POST',
        headers: {
          'Content-Type': file.type,
          'x-upsert': 'true'
        },
        body: file
      }, true)
      return baseUrl + '/storage/v1/object/public/' + bucket + '/' + objectPath
    }
  }
}

export default ({ $config }, inject) => {
  const client = createSupabaseClient({
    url: $config ? $config.supabaseUrl : '',
    anonKey: $config ? $config.supabaseAnonKey : '',
    mediaBucket: $config ? $config.supabaseMediaBucket : 'media'
  })
  inject('supabase', client)
}
