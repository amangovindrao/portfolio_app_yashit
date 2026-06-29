-- ════════════════════════════════════════════════════════════════════════════
--  PortfolioOS — 0010 · Expanded RBAC roles (additive)
--  Adds the SaaS role tiers between the existing ones. `array_position` over
--  enum_range (used by has_workspace_role) automatically respects this order,
--  so the privilege hierarchy stays correct with no policy changes.
--
--  Privilege order (most → least):
--    owner > super_admin > admin > manager > editor > content_writer >
--    viewer > guest
-- ════════════════════════════════════════════════════════════════════════════

alter type workspace_role add value if not exists 'super_admin' after 'owner';
alter type workspace_role add value if not exists 'manager' after 'admin';
alter type workspace_role add value if not exists 'content_writer' after 'editor';

-- workspace_members.role keeps its existing default ('viewer'); RLS helper
-- functions need no change because they compare by enum ordinal position.
