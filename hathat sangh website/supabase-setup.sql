-- Hathat Sangh — cloud data for static site (run in Supabase → SQL Editor)
-- Steps: (1) Create free project at https://supabase.com
--        (2) Run this entire script in SQL Editor
--        (3) Authentication → Users → Add user (club admin email + strong password)
--        (4) Project Settings → API: copy Project URL + anon public key into index.html → window.HATHAT_CLOUD
--        (5) Deploy index.html to any static host; open site → Admin → Backup → Server login

CREATE TABLE IF NOT EXISTS public.club_site_data (
  slug text PRIMARY KEY CHECK (slug IN ('public', 'private')),
  data jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.club_site_data ENABLE ROW LEVEL SECURITY;

-- Anyone may read only the public payload (gallery, events, news). Private row = subscribers; admin-only.
DROP POLICY IF EXISTS "club_data_select" ON public.club_site_data;
CREATE POLICY "club_data_select"
  ON public.club_site_data FOR SELECT
  TO anon, authenticated
  USING (slug = 'public' OR auth.role() = 'authenticated');

DROP POLICY IF EXISTS "club_data_insert" ON public.club_site_data;
CREATE POLICY "club_data_insert"
  ON public.club_site_data FOR INSERT
  TO authenticated
  WITH CHECK (true);

DROP POLICY IF EXISTS "club_data_update" ON public.club_site_data;
CREATE POLICY "club_data_update"
  ON public.club_site_data FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "club_data_delete" ON public.club_site_data;
CREATE POLICY "club_data_delete"
  ON public.club_site_data FOR DELETE
  TO authenticated
  USING (true);
