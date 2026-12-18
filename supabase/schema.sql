-- ============================================================================
-- SCHEMA SUPABASE POUR AFEMC-CI (https://www.afemc-ci.com)
-- À exécuter une seule fois dans : Supabase Dashboard -> SQL Editor -> New query
-- ============================================================================

-- 1. Sections de contenu (clé/valeur JSONB)
create table if not exists public.site_sections (
  key text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 2. Slides de la bannière d'accueil
create table if not exists public.hero_slides (
  id uuid primary key default gen_random_uuid(),
  image_url text not null,
  alt text not null default 'AFEMC-CI',
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 3. Groupes d'objectifs
create table if not exists public.objectives (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  items jsonb not null default '[]'::jsonb,
  image_url text not null default '/images/TROPHEE.jpeg',
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 4. Membres (Bureau Exécutif & Présidentes Honoraires)
create table if not exists public.executive_members (
  id uuid primary key default gen_random_uuid(),
  category text not null check (category in ('bureau', 'honoraire')),
  name text not null,
  position text not null,
  photo_url text not null default '/images/logo-AFEM-CI2.png',
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 5. Albums de la photothèque
create table if not exists public.photo_albums (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  cover_image text not null default '/images/audiance.jpg',
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 6. Photos dans les albums
create table if not exists public.photos (
  id uuid primary key default gen_random_uuid(),
  album_slug text not null references public.photo_albums(slug) on update cascade on delete cascade,
  image_url text not null,
  caption text not null default '',
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 7. Vidéos YouTube de la vidéothèque
create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  youtube_id text not null,
  title text not null,
  description text not null default '',
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 8. Messages envoyés via le formulaire de contact
create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  nom text not null,
  prenom text not null default '',
  email text not null,
  telephone text not null default '',
  objet text not null default 'Contact site web',
  message text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- SÉCURITÉ RLS (Row Level Security)
-- Lecture publique pour le contenu ; écriture réservée à l'admin authentifié
-- Formulaire contact : envoi public, lecture/suppression réservées à l'admin
-- ============================================================================
alter table public.site_sections enable row level security;
alter table public.hero_slides enable row level security;
alter table public.objectives enable row level security;
alter table public.executive_members enable row level security;
alter table public.photo_albums enable row level security;
alter table public.photos enable row level security;
alter table public.videos enable row level security;
alter table public.contact_messages enable row level security;

-- Helper policies (idempotent drop + create)
drop policy if exists "public_read_site_sections" on public.site_sections;
create policy "public_read_site_sections" on public.site_sections for select using (true);
drop policy if exists "auth_write_site_sections" on public.site_sections;
create policy "auth_write_site_sections" on public.site_sections for all to authenticated using (true) with check (true);

drop policy if exists "public_read_hero_slides" on public.hero_slides;
create policy "public_read_hero_slides" on public.hero_slides for select using (true);
drop policy if exists "auth_write_hero_slides" on public.hero_slides;
create policy "auth_write_hero_slides" on public.hero_slides for all to authenticated using (true) with check (true);

drop policy if exists "public_read_objectives" on public.objectives;
create policy "public_read_objectives" on public.objectives for select using (true);
drop policy if exists "auth_write_objectives" on public.objectives;
create policy "auth_write_objectives" on public.objectives for all to authenticated using (true) with check (true);

drop policy if exists "public_read_executive_members" on public.executive_members;
create policy "public_read_executive_members" on public.executive_members for select using (true);
drop policy if exists "auth_write_executive_members" on public.executive_members;
create policy "auth_write_executive_members" on public.executive_members for all to authenticated using (true) with check (true);

drop policy if exists "public_read_photo_albums" on public.photo_albums;
create policy "public_read_photo_albums" on public.photo_albums for select using (true);
drop policy if exists "auth_write_photo_albums" on public.photo_albums;
create policy "auth_write_photo_albums" on public.photo_albums for all to authenticated using (true) with check (true);

drop policy if exists "public_read_photos" on public.photos;
create policy "public_read_photos" on public.photos for select using (true);
drop policy if exists "auth_write_photos" on public.photos;
create policy "auth_write_photos" on public.photos for all to authenticated using (true) with check (true);

drop policy if exists "public_read_videos" on public.videos;
create policy "public_read_videos" on public.videos for select using (true);
drop policy if exists "auth_write_videos" on public.videos;
create policy "auth_write_videos" on public.videos for all to authenticated using (true) with check (true);

drop policy if exists "public_insert_contact_messages" on public.contact_messages;
create policy "public_insert_contact_messages" on public.contact_messages for insert to anon, authenticated with check (true);
drop policy if exists "auth_manage_contact_messages" on public.contact_messages;
create policy "auth_manage_contact_messages" on public.contact_messages for all to authenticated using (true) with check (true);

-- ============================================================================
-- STORAGE BUCKET PUBLIC "media" (images uploadées depuis l'admin)
-- ============================================================================
insert into storage.buckets (id, name, public)
values ('media', 'media', true)
on conflict (id) do update set public = true;

drop policy if exists "public_read_media" on storage.objects;
create policy "public_read_media" on storage.objects
  for select using (bucket_id = 'media');

drop policy if exists "auth_upload_media" on storage.objects;
create policy "auth_upload_media" on storage.objects
  for insert to authenticated with check (bucket_id = 'media');

drop policy if exists "auth_update_media" on storage.objects;
create policy "auth_update_media" on storage.objects
  for update to authenticated using (bucket_id = 'media') with check (bucket_id = 'media');

drop policy if exists "auth_delete_media" on storage.objects;
create policy "auth_delete_media" on storage.objects
  for delete to authenticated using (bucket_id = 'media');

-- ============================================================================
-- DONNÉES INITIALES (basées sur votre site actuel)
-- ============================================================================

insert into public.site_sections (key, data) values
  ('hero', '{"title": "AFEMC-CI"}'::jsonb),
  ('about_home', '{
    "text": "Nous sommes l''Association des Femmes Chercheures et Enseignantes Chercheures de Côte d''Ivoire (AFEMC-CI), une organisation dédiée à la promotion des droits et de l''épanouissement professionnel des femmes dans l''enseignement supérieur et la recherche. Fondée le 14 janvier 1995, l''AFEMC-CI regroupe des enseignantes chercheures et des chercheures de toutes les universités et centres de recherche en Côte d''Ivoire.",
    "photoMiddle": "/images/TROPHEE.jpeg",
    "photoBottom": "/images/accueil2.png"
  }'::jsonb),
  ('news_video', '{
    "featuredTitle": "Journée mondiale du rein",
    "videoUrl": "https://www.youtube.com/embed/2L8d_ihJ6_k",
    "marqueeText": "Célébration de la journée Mondiale du rein avec le CNPTIR en partenariat avec l''INSP."
  }'::jsonb),
  ('presentation', '{
    "heading": "Pourquoi l''AFEMC-CI ?",
    "content": "Notre société éprouve de plus en plus le besoin de faire appel à toutes ses forces vives pour sortir de la pauvreté et promouvoir le développement. Le rôle des femmes dans la réalisation de ces objectifs est indéniable. Bien qu''il soit apparu clairement, surtout au cours de ces décennies, que les femmes ont été, de tout temps des acteurs de l''équilibre et du progrès social, l''accent est mis sur la nécessité de valoriser davantage leur potentiel créatif face aux défis à venir. Dans la communauté nationale, les femmes chercheures et enseignant-chercheures sont, du fait de leurs activités de recherche et d''éducation au sein de la société, très sensibles au rapport de la femme avec le développement. En outre, elles sont au cœur des stratégies de résolutions des problèmes rencontrés dans leurs domaines de compétences. Aussi, conscientes des efforts à conjuguer pour relever le défi du développement inclusif, les femmes chercheures et enseignant–chercheures de Côte d''Ivoire, de toutes disciplines et de toutes institutions, ont-elles éprouvé la nécessité de créer une association savante et apolitique. Elle a pour but d''apporter sa contribution au développement de la nation par la promotion des femmes chercheures.",
    "imageUrl": "/images/presidente.png",
    "imageAlt": "Présidente"
  }'::jsonb),
  ('missions', '{
    "title": "L’AFEMC-CI a pour missions de :",
    "missions": [
      "Promouvoir la femme chercheure dans son cadre institutionnel.",
      "Appuyer les initiatives des femmes chercheures auprès des organisations gouvernementales et non-gouvernementales dans la recherche pour le développement.",
      "Positionner l’Association comme une institution de référence en Côte d’Ivoire."
    ],
    "additionalInfo": "Pour assurer ces missions, l’AFEMC-CI devra capter un maximum de ressources humaines et financières.",
    "imageUrl": "/images/missions.png",
    "imageAlt": "Mission Image"
  }'::jsonb),
  ('contact_info', '{
    "address": "Ecole Normale Supérieure d''Abidjan",
    "email": "afemcci@gmail.com",
    "phones": "0778094874 / 0789790600",
    "facebook": "",
    "instagram": "",
    "linkedin": ""
  }'::jsonb),
  ('structure_content', '{
    "intro": "L’Association des Femmes Chercheures de Côte d’Ivoire est constituée de six (6) organes : Assemblée Générale (AG), Bureau Exécutif (BE), Comité d’Orientation Scientifique (COS), Secrétariats de Sections (SS), Points Focaux (PF), Commissariat aux Comptes (CC).",
    "organs": [
      {
        "title": "Assemblée Générale",
        "text": "C’est l’organe suprême de l’Association qui en définit la politique générale et fixe les grandes orientations. Elle tient une AGO une fois par semestre (juin et mi-novembre)."
      },
      {
        "title": "Bureau Exécutif",
        "text": "C’est l’organe d’exécution des décisions de l’Assemblée Générale. La Présidente est élue tandis que les autres membres de son bureau sont nommés par ses soins."
      },
      {
        "title": "Comité d’Orientation Scientifique (COS)",
        "text": "C’est un organe consultatif dont les membres sont désignés par la Présidente de l’AFEMC-CI en fonction de leurs compétences."
      },
      {
        "title": "Secrétariats de Sections (SS)",
        "text": "Représentations de l’Association dans les institutions universitaires, les grandes écoles et les centres de recherche."
      },
      {
        "title": "Points Focaux (PF)",
        "text": "Démembrements des SS au sein des UFR ou des Départements."
      },
      {
        "title": "Commissariat aux Comptes (CC)",
        "text": "Organe de contrôle qui s’assure de la régularité des dépenses et de la déclaration de toutes les entrées financières."
      }
    ]
  }'::jsonb)
on conflict (key) do nothing;

-- Hero slides (insérés uniquement si la table est vide)
insert into public.hero_slides (image_url, alt, sort_order)
select * from (values
  ('/images/hero_bg.jpg', 'Image 1', 1),
  ('/images/obj.jpg', 'Image 2', 2),
  ('/images/slide2.jpg', 'Image 3', 3)
) as v(image_url, alt, sort_order)
where not exists (select 1 from public.hero_slides);

-- Objectifs (insérés uniquement si la table est vide)
insert into public.objectives (title, items, image_url, sort_order)
select * from (values
  (
    'Promotion et Valorisation des Compétences des Femmes Chercheures et Enseignants Chercheures',
    '["Valoriser et mettre à la disposition de la communauté nationale et internationale les compétences et l’expertise des femmes chercheures ;", "Créer un cadre de rencontres scientifiques, de solidarité et d’échanges entre les femmes chercheures et les autres acteurs de la communauté nationale et internationale ;", "Développer un esprit d’équipe dans le monde des chercheures."]'::jsonb,
    '/images/TROPHEE.jpeg',
    1
  ),
  (
    'Renforcement de capacités et Développement Professionnel',
    '["Assurer le renforcement des capacités des femmes chercheures dans leurs domaines de compétences et en explorer d’autres ;", "Contribuer à la sensibilisation, à la formation et à l’éducation des femmes et des jeunes filles."]'::jsonb,
    '/images/climat.jpg',
    2
  ),
  (
    'Recherches de Financements et Soutien aux Projets',
    '["Rechercher les financements pour les projets mono ou pluridisciplinaires en faveur des femmes."]'::jsonb,
    '/images/microscope.png',
    3
  )
) as v(title, items, image_url, sort_order)
where not exists (select 1 from public.objectives);

-- Membres (Bureau exécutif + Présidentes honoraires)
insert into public.executive_members (category, name, position, photo_url, sort_order)
select * from (values
  ('bureau', 'Dr(MC) NOBAH KACOU-WODJE', 'Présidente', '/images/presidenteok.jpg', 1),
  ('bureau', 'Dr(MC) OUATTARA FATOU SCHERAZADE EPSE SORO', 'Vice-Présidente', '/images/vicepresidente.png', 2),
  ('bureau', 'Dr(MC) SEU NETTO MIREILLE ANOI', 'Secrétaire à l’organisation', '/images/secretaire a l organisation.png', 3),
  ('bureau', 'Dr (MC) BEDE AFFOUE LUCIE BAGAYOKO', 'Secrétaire adjointe à l’organisation', '/images/secretaire a l organisation adjoint.png', 4),
  ('bureau', 'Dr(MC) TAPE PULCHERIE KOFFI', 'Secrétaire administrative', '/images/secretaire administrative.png', 5),
  ('bureau', 'Dr(MCA) MELANIE TIA', 'Secrétaire administrative adjointe', '/images/secretaire administrative adjoint.png', 6),
  ('bureau', 'Dr(MC) ADAYE AKOUA ASUINTA', 'Secrétaire scientifique', '/images/secretaire scientifique.png', 7),
  ('bureau', 'Dr(MR) MGBESSO NADEGE KOUADIO', 'Secrétaire scientifique adjointe', '/images/secretaire scientifique adjoint.png', 8),
  ('bureau', 'Dr AMALACHI N’CHO YAYO', 'Trésorière générale', '/images/tresoriere generale.png', 9),
  ('bureau', 'Dr OUATTARA ANNETTE', 'Trésorière générale adjointe', '/images/ANNETTE.jpg', 10),
  ('honoraire', 'PROFESSEURE TIDOU ABIBA SANOGO EPSE KONE', 'Présidente de 1996 à 2015', '/images/tidou.png', 1),
  ('honoraire', 'PROFESSEURE RITA KAKOU EPSE YAO', 'Présidente de 2016 à 2022', '/images/rita yao.png', 2)
) as v(category, name, position, photo_url, sort_order)
where not exists (select 1 from public.executive_members);

-- Albums photothèque
insert into public.photo_albums (slug, title, cover_image, sort_order) values
  ('audiences', 'Partenariats', '/images/audiance.jpg', 1),
  ('journee-scientifique', 'Journée scientifique', '/images/audiance2.jpg', 2)
on conflict (slug) do nothing;

-- Photos
insert into public.photos (album_slug, image_url, caption, sort_order)
select * from (values
  ('audiences', '/images/audiance.jpg', '', 1),
  ('audiences', '/images/audiance3.jpg', '', 2),
  ('audiences', '/images/partenariat1.png', '', 3),
  ('audiences', '/images/partenariat2.png', '', 4),
  ('audiences', '/images/partenariat3.jpg', '', 5),
  ('audiences', '/images/partenariat4.jpg', '', 6),
  ('audiences', '/images/partenariat5.jpg', '', 7),
  ('audiences', '/images/partenariat6.jpg', '', 8),
  ('audiences', '/images/partenariat7.jpg', '', 9),
  ('journee-scientifique', '/images/audiance2.jpg', '', 1),
  ('journee-scientifique', '/images/seminaire1.jpg', '', 2),
  ('journee-scientifique', '/images/remise.jpg', '', 3),
  ('journee-scientifique', '/images/goupe.jpg', '', 4),
  ('journee-scientifique', '/images/groupe2.jpg', '', 5),
  ('journee-scientifique', '/images/allocpresidente.jpg', '', 6),
  ('journee-scientifique', '/images/journee.jpg', '', 7),
  ('journee-scientifique', '/images/journeescientifique2.jpg', '', 8)
) as v(album_slug, image_url, caption, sort_order)
where not exists (select 1 from public.photos);

-- Vidéos
insert into public.videos (youtube_id, title, description, sort_order)
select * from (values
  ('5DKPkFZF95A', 'Investiture de la Présidente', 'Cérémonie d''investiture de la nouvelle présidente de l''association.', 1),
  ('2L8d_ihJ6_k', 'Journée mondiale du rein', 'Célébration de la journée Mondiale du rein avec le CNPTIR en partenariat avec l''INSP.', 2),
  ('CmR_e2YBIvs', 'LEADERSHIP FEMININ AFEMC CI UNA exhorte les femmes...', 'LEADERSHIP FEMININ AFEMC CI UNA exhorte les femmes...', 3),
  ('f0IwNHVdn4k', 'Signature de convention avec UVCI', 'Un partenariat a été signé entre UVCI et AFEMC-CI pour le meilleure de la recherche Ivoirienne.', 4),
  ('FljIew8aKok', 'Conférence-débat AFEMC-CI du 24 mars 2023', 'Conférence-débat AFEMC-CI du 24 mars 2023', 5)
) as v(youtube_id, title, description, sort_order)
where not exists (select 1 from public.videos);
