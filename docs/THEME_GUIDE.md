# PortfolioOS — Theme & Template Guide

The theme engine is **data-driven**: a theme is a `ThemePalette` (data), and a
portfolio template is a `PortfolioTemplate` (data). Adding either never requires
changing widget code.

## Design tokens
`lib/design_system/tokens/` — spacing, radii, elevation, motion durations,
curves, opacity, blur, breakpoints, typography, icon sizes. Widgets must use
tokens, never literals.

## Theme variants (app chrome)
- `ThemeVariant`: Glass, Liquid Glass, Dark Glass, Minimal, Professional.
- `ThemePalette` holds every color + glass token. `AppTheme.fromPalette` builds
  a Material 3 `ThemeData` plus an `AppGlassTheme` `ThemeExtension` carrying
  glass tint/border/blur and the scaffold gradient.
- Custom themes load from the `themes` table via `ThemePalette.fromMap` — no
  code change.

### Add a built-in variant
1. Add a value to `ThemeVariant`.
2. Add its `ThemePalette` to `ThemePalette._builtIn`.
That's it — the Settings picker is generated from `ThemeVariant.values`.

### Glass components
`GlassContainer` reads `AppGlassTheme` from the active theme, so every surface
adapts to the selected variant automatically.

## Accessibility overrides
`SettingsController` drives reduced-motion, high-contrast and text-scale, applied
in `PortfolioOsApp` via a `MediaQuery` override and a high-contrast `ThemeData`
transform.

## Portfolio templates (presentation over identical content)
`features/theme/domain/portfolio_template.dart`:
- `PortfolioTemplate` defines `sectionOrder`, `layout`, `glassIntensity` and a
  `themeVariantId`. Content is never changed — only layout.
- `TemplateRegistry` ships built-ins (Developer, Designer, Founder, Minimal) and
  exposes `register()` so a future marketplace can install templates at runtime.
- Load custom templates from a row via `PortfolioTemplate.fromMap`.

### Add a template
Register a `PortfolioTemplate` (built-in list or `TemplateRegistry.register`).
No app changes required to render it.
