-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0008 · Additional section fields (additive)
--  Adds the columns the Experience and Education editors need. Purely additive:
--  no existing column is changed, so prior data and code are unaffected.
-- ════════════════════════════════════════════════════════════════════════════

alter table public.experience
  add column if not exists employment_type text,
  add column if not exists website text,
  add column if not exists technologies text[] not null default '{}';

alter table public.education
  add column if not exists location text,
  add column if not exists grade text;

-- Certificates & achievements already carry every field their editors need.
