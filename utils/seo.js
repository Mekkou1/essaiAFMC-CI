export const SITE_URL = 'https://www.afemc-ci.com'
export const SITE_NAME = 'AFEMC-CI'
export const DEFAULT_IMAGE = `${SITE_URL}/images/logo-AFEM-CI2.png`
export const DEFAULT_KEYWORDS = 'AFEMC-CI, Association des Femmes Chercheures, Enseignantes Chercheures, Côte d\'Ivoire, recherche scientifique, enseignement supérieur, promotion professionnelle, renforcement de capacités, financements'

export function buildSeoHead ({ title, description, path = '/', image = DEFAULT_IMAGE, keywords = DEFAULT_KEYWORDS, noindex = false }) {
  const fullUrl = `${SITE_URL}${path.startsWith('/') ? path : `/${path}`}`
  const absoluteImage = image.startsWith('http') ? image : `${SITE_URL}${image.startsWith('/') ? image : `/${image}`}`
  const meta = [
    { hid: 'description', name: 'description', content: description },
    { hid: 'keywords', name: 'keywords', content: keywords },
    { hid: 'og:type', property: 'og:type', content: 'website' },
    { hid: 'og:locale', property: 'og:locale', content: 'fr_CI' },
    { hid: 'og:site_name', property: 'og:site_name', content: SITE_NAME },
    { hid: 'og:title', property: 'og:title', content: `${title} - ${SITE_NAME}` },
    { hid: 'og:description', property: 'og:description', content: description },
    { hid: 'og:image', property: 'og:image', content: absoluteImage },
    { hid: 'og:url', property: 'og:url', content: fullUrl },
    { hid: 'twitter:card', name: 'twitter:card', content: 'summary_large_image' },
    { hid: 'twitter:title', name: 'twitter:title', content: `${title} - ${SITE_NAME}` },
    { hid: 'twitter:description', name: 'twitter:description', content: description },
    { hid: 'twitter:image', name: 'twitter:image', content: absoluteImage }
  ]

  if (noindex) {
    meta.push({ hid: 'robots', name: 'robots', content: 'noindex, nofollow' })
  }

  return {
    title: `${title} - ${SITE_NAME}`,
    meta,
    link: noindex
      ? []
      : [{ hid: 'canonical', rel: 'canonical', href: fullUrl }]
  }
}
