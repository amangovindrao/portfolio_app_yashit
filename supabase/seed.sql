-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — Seed Data
--  System themes are workspace-agnostic (workspace_id is null + is_system).
--  These mirror the built-in palettes in lib/design_system/theme/theme_palette.
-- ════════════════════════════════════════════════════════════════════════════

insert into public.themes (label, is_system, brightness, tokens)
values
  ('Glass',        true, 'light', '{"id":"glass","primary":5926143}'::jsonb),
  ('Liquid Glass', true, 'light', '{"id":"liquidGlass","primary":49873}'::jsonb),
  ('Dark Glass',   true, 'dark',  '{"id":"darkGlass","primary":8163071}'::jsonb),
  ('Minimal',      true, 'light', '{"id":"minimal","primary":1118481}'::jsonb),
  ('Professional', true, 'light', '{"id":"professional","primary":681922}'::jsonb)
on conflict do nothing;
