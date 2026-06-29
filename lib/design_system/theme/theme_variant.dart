/// Built-in theme variants. Future SaaS users can register custom variants
/// whose palettes are loaded from the `themes` table — the engine is fully
/// data-driven, so no new variant ever requires a code change beyond
/// supplying a [ThemePalette].
enum ThemeVariant {
  glass('Glass'),
  liquidGlass('Liquid Glass'),
  darkGlass('Dark Glass'),
  minimal('Minimal'),
  professional('Professional');

  const ThemeVariant(this.label);
  final String label;

  static ThemeVariant fromId(String? id) => ThemeVariant.values.firstWhere(
    (v) => v.name == id,
    orElse: () => ThemeVariant.glass,
  );
}
