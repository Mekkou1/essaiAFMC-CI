function isLocalhost () {
  if (!process.client) { return false }
  const host = window.location.hostname
  return host === 'localhost' || host === '127.0.0.1'
}

export default async function ({ $supabase, $config, redirect, route }) {
  // En génération statique côté serveur, la session vit dans localStorage côté client
  if (!process.client) { return }
  const base = ($config && $config.adminBase) ? $config.adminBase : '/espace-gestion-afemc'
  const loginPath = `${base}/login`
  if (route.path === loginPath) { return }

  if (!$supabase || !$supabase.isConfigured) {
    // Mode aperçu autorisé uniquement en local (jamais en production)
    if (isLocalhost() && window.sessionStorage.getItem('afemci_local_preview') === '1') {
      return
    }
    return redirect(`${loginPath}?setup=missing`)
  }

  const session = await $supabase.getSession()
  if (!session) {
    return redirect(`${loginPath}?redirect=${encodeURIComponent(route.fullPath)}`)
  }
}
