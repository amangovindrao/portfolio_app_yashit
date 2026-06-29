-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0007 · CMS Lifecycle Columns (additive)
--  The generic CMS engine (lib/shared/data/base_cms_repository.dart) gives every
--  section Pin / Feature / manual Ordering. This migration guarantees the
--  backing columns exist uniformly across all CMS-managed content tables.
--
--  `projects.featured` is folded into the standard `is_featured` to avoid two
--  columns meaning the same thing (Single Source of Truth).
-- ════════════════════════════════════════════════════════════════════════════

do $$
declare
  t text;
  cms_tables text[] := array[
    'portfolio','portfolio_sections','projects','experience','education',
    'skills','certificates','achievements','blogs','gallery','resume'
  ];
begin
  foreach t in array cms_tables loop
    execute format(
      'alter table public.%I add column if not exists is_pinned boolean not null default false;', t);
    execute format(
      'alter table public.%I add column if not exists is_featured boolean not null default false;', t);
    execute format(
      'alter table public.%I add column if not exists position integer not null default 0;', t);
  end loop;
end $$;

-- Fold the legacy projects.featured flag into the standard column, then drop it.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'projects' and column_name = 'featured'
  ) then
    update public.projects set is_featured = featured where featured is true;
    alter table public.projects drop column featured;
  end if;
end $$;

-- Ordering/feature lookups used by list queries.
create index if not exists idx_projects_order
  on public.projects (workspace_id, is_pinned desc, position asc);
create index if not exists idx_skills_order
  on public.skills (workspace_id, position asc);
create index if not exists idx_certificates_order
  on public.certificates (workspace_id, position asc);

-- Trigram indexes powering fast ILIKE search.
create index if not exists idx_projects_title_trgm
  on public.projects using gin (title gin_trgm_ops);
create index if not exists idx_skills_name_trgm
  on public.skills using gin (name gin_trgm_ops);
