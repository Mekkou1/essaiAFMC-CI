function isLocalhost () {
  if (!process.client) { return false }
  const host = window.location.hostname
  return host === 'localhost' || host === '127.0.0.1'
}

export default async function ({ $supabase, redirect, route }) {
  // En génération statique côté serveur, la session vit dans localStorage côté client
  if (!process.client) { return }
  if (route.path === '/admin/login') { return }

  if (!$supabase || !$supabase.isConfigured) {
    // Mode aperçu autorisé uniquement en local (jamais en production)
    if (isLocalhost() && window.sessionStorage.getItem('afemci_local_preview') === '1') {
      return
    }
    return redirect('/admin/login?setup=missing')
  }

  const session = await $supabase.getSession()
  if (!session) {
    return redirect('/admin/login?redirect=' + encodeURIComponent(route.fullPath))
  }
}
