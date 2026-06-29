/// The audience a portfolio template targets.
enum TemplateAudience {
  developer,
  designer,
  founder,
  researcher,
  student,
  freelancer,
  agency,
  corporate,
  minimal,
  creative,
}

/// A portfolio template = pure *presentation* over the same content. It defines
/// section order and layout/visual intensity; it never changes the underlying
/// data. New templates are just data (built-in here, or loaded from the
/// `themes`/templates table later) so they install without code changes —
/// satisfying the "data remains identical, only layout changes" requirement.
class PortfolioTemplate {
  const PortfolioTemplate({
    required this.id,
    required this.name,
    required this.audience,
    required this.description,
    required this.sectionOrder,
    required this.layout,
    required this.glassIntensity,
    required this.themeVariantId,
  });

  factory PortfolioTemplate.fromMap(Map<String, dynamic> map) {
    return PortfolioTemplate(
      id: map['id'] as String,
      name: map['name'] as String? ?? 'Template',
      audience: TemplateAudience.values.firstWhere(
        (a) => a.name == map['audience'],
        orElse: () => TemplateAudience.minimal,
      ),
      description: map['description'] as String? ?? '',
      sectionOrder:
          (map['section_order'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      layout: map['layout'] as String? ?? 'stack',
      glassIntensity: (map['glass_intensity'] as num?)?.toDouble() ?? 1.0,
      themeVariantId: map['theme_variant_id'] as String? ?? 'glass',
    );
  }

  final String id;
  final String name;
  final TemplateAudience audience;
  final String description;
  final List<String> sectionOrder;
  final String layout; // stack | grid | split | timeline
  final double glassIntensity; // 0..1 multiplier over the theme's blur/tint
  final String themeVariantId;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'audience': audience.name,
    'description': description,
    'section_order': sectionOrder,
    'layout': layout,
    'glass_intensity': glassIntensity,
    'theme_variant_id': themeVariantId,
  };
}

/// Registry of installable templates. Built-ins are bundled; a future
/// marketplace can register additional ones at runtime via [register] — no app
/// changes required.
class TemplateRegistry {
  TemplateRegistry._();
  static final TemplateRegistry instance = TemplateRegistry._();

  final Map<String, PortfolioTemplate> _templates = {
    for (final t in _builtIns) t.id: t,
  };

  List<PortfolioTemplate> get all => _templates.values.toList(growable: false);

  PortfolioTemplate? byId(String id) => _templates[id];

  List<PortfolioTemplate> byAudience(TemplateAudience audience) =>
      all.where((t) => t.audience == audience).toList(growable: false);

  /// Install/replace a template at runtime (e.g. from the marketplace).
  void register(PortfolioTemplate template) =>
      _templates[template.id] = template;

  static const List<PortfolioTemplate> _builtIns = [
    PortfolioTemplate(
      id: 'developer',
      name: 'Developer',
      audience: TemplateAudience.developer,
      description: 'Projects-first layout with a tech-stack showcase.',
      sectionOrder: [
        'hero',
        'projects',
        'skills',
        'experience',
        'education',
        'certificates',
        'contact',
      ],
      layout: 'grid',
      glassIntensity: 1,
      themeVariantId: 'darkGlass',
    ),
    PortfolioTemplate(
      id: 'designer',
      name: 'Designer',
      audience: TemplateAudience.designer,
      description: 'Gallery-led, visual-heavy presentation.',
      sectionOrder: ['hero', 'gallery', 'projects', 'about', 'contact'],
      layout: 'masonry',
      glassIntensity: 1,
      themeVariantId: 'liquidGlass',
    ),
    PortfolioTemplate(
      id: 'founder',
      name: 'Founder',
      audience: TemplateAudience.founder,
      description: 'Narrative-first with achievements and ventures.',
      sectionOrder: ['hero', 'about', 'achievements', 'experience', 'contact'],
      layout: 'split',
      glassIntensity: 0.8,
      themeVariantId: 'professional',
    ),
    PortfolioTemplate(
      id: 'minimal',
      name: 'Minimal',
      audience: TemplateAudience.minimal,
      description: 'Typography-driven, distraction-free.',
      sectionOrder: ['hero', 'about', 'projects', 'contact'],
      layout: 'stack',
      glassIntensity: 0.4,
      themeVariantId: 'minimal',
    ),
  ];
}
