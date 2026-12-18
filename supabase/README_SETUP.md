# Guide de mise en ligne 100 % gratuite (Netlify + Supabase)

Votre frontend est déjà hébergé sur **Netlify**.
Vous n'avez **aucun serveur backend à louer** : **Supabase** (offre gratuite) sert de backend complet :
- Base de données PostgreSQL (500 Mo gratuits)
- Authentification admin sécurisée (Email + mot de passe)
- Stockage d'images public `media` (1 Go gratuit)
- API REST automatique sécurisée par RLS

---

## Étape 1 — Créer le projet Supabase (2 min)

1. Allez sur https://supabase.com et créez un compte gratuit.
2. Cliquez sur **New project**, donnez-lui un nom (ex. `afemc-ci`), choisissez la région Europe (Paris ou Francfort) et définissez un mot de passe fort.
3. Dans **SQL Editor → New query**, copiez-collez tout le contenu du fichier `supabase/schema.sql`, puis cliquez sur **Run**.
   - Cela crée les 8 tables, la sécurité RLS, le bucket Storage public `media`, et importe toutes vos données actuelles.

## Étape 2 — Créer votre compte administrateur

1. Dans Supabase : **Authentication → Providers → Email** :
   - Désactivez **Allow new users to sign up** (empêche toute personne externe de créer un compte).
   - Sauvegardez.
2. Dans **Authentication → Users → Add user → Create new user** :
   - Saisissez l'e-mail admin et un mot de passe fort.
   - Cochez **Auto Confirm User**.
3. Dans **Authentication → URL Configuration** :
   - **Site URL** : `https://www.afemc-ci.com`
   - **Redirect URLs** : `https://www.afemc-ci.com/**`

## Étape 3 — Configurer Netlify (variables d'environnement)

1. Dans Supabase : **Project Settings → API**, copiez :
   - **Project URL** (`https://xxxx.supabase.co`)
   - **anon public** key *(ne copiez JAMAIS la clé `service_role` !)*
2. Dans Netlify : **Site settings → Environment variables → Add a variable** :
   - `SUPABASE_URL` = votre Project URL
   - `SUPABASE_ANON_KEY` = votre clé `anon public`
   - `SUPABASE_MEDIA_BUCKET` = `media`
   - `NODE_VERSION` = `18`
   - `NODE_OPTIONS` = `--openssl-legacy-provider`
3. Dans Netlify : **Deploys → Trigger deploy → Clear cache and deploy site**.

*(Le fichier `netlify.toml` à la racine configure déjà `npm run generate`, le dossier `dist`, la redirection `/admin -> /admin/dashboard`, le fallback SPA et les en-têtes `noindex` sur `/admin/*`.)*

## Étape 4 — Vérifier le domaine `www.afemc-ci.com`

1. Dans Netlify : **Domain management** → assurez-vous que `www.afemc-ci.com` est le domaine principal et que `afemc-ci.com` redirige vers `www.afemc-ci.com` avec HTTPS actif.
2. Testez l'admin : https://www.afemc-ci.com/admin/login

## Remarque sur l'offre gratuite Supabase

Un projet Supabase gratuit se met en pause après **7 jours sans aucune requête**. Il se réactive en 1 clic dans le tableau de bord Supabase.
