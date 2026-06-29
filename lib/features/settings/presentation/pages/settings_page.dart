import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/settings_provider.dart';
import '../../../../app/providers/theme_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/components/layout/responsive_scaffold.dart';
import '../../../../design_system/theme/theme_variant.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Settings: appearance (theme variant + mode), accessibility (reduce motion,
/// high contrast, text size) and language. Every control is persisted and
/// applied app-wide immediately. Strings are localized (en/hi/es).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final settingsCtrl = ref.read(settingsProvider.notifier);
    final variant = ref.watch(themeControllerProvider);
    final mode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
          children: [
            Text(l.settingsTitle, style: context.textStyles.headlineSmall),
            const SizedBox(height: Spacing.lg),

            // ── Appearance ──────────────────────────────────────────────────
            _Section(
              title: l.settingsAppearance,
              children: [
                Text(
                  l.settingsThemeVariant,
                  style: context.textStyles.labelLarge,
                ),
                const SizedBox(height: Spacing.sm),
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final v in ThemeVariant.values)
                      ChoiceChip(
                        label: Text(v.label),
                        selected: variant == v,
                        onSelected: (_) => ref
                            .read(themeControllerProvider.notifier)
                            .setVariant(v),
                      ),
                  ],
                ),
                const SizedBox(height: Spacing.md),
                Text(l.settingsThemeMode, style: context.textStyles.labelLarge),
                const SizedBox(height: Spacing.sm),
                SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(l.settingsModeSystem),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(l.settingsModeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(l.settingsModeDark),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) =>
                      ref.read(themeModeProvider.notifier).setMode(s.first),
                ),
              ],
            ),

            // ── Accessibility ───────────────────────────────────────────────
            _Section(
              title: l.settingsAccessibility,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.settingsReduceMotion),
                  value: settings.reducedMotion,
                  onChanged: (v) => settingsCtrl.setReducedMotion(value: v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.settingsHighContrast),
                  value: settings.highContrast,
                  onChanged: (v) => settingsCtrl.setHighContrast(value: v),
                ),
                const SizedBox(height: Spacing.sm),
                Text(
                  '${l.settingsTextSize}: '
                  '${(settings.textScale * 100).round()}%',
                  style: context.textStyles.labelLarge,
                ),
                Slider(
                  value: settings.textScale,
                  min: 0.8,
                  max: 1.6,
                  divisions: 8,
                  label: '${(settings.textScale * 100).round()}%',
                  onChanged: settingsCtrl.setTextScale,
                ),
              ],
            ),

            // ── Language ────────────────────────────────────────────────────
            _Section(
              title: l.settingsLanguage,
              children: [
                DropdownButtonFormField<String>(
                  value: settings.localeCode,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'system',
                      child: Text(l.languageSystem),
                    ),
                    const DropdownMenuItem(value: 'en', child: Text('English')),
                    const DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                    const DropdownMenuItem(value: 'es', child: Text('Español')),
                  ],
                  onChanged: (v) => settingsCtrl.setLocale(v ?? 'system'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.lg),
      child: GlassContainer(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.textStyles.titleMedium),
            const SizedBox(height: Spacing.md),
            ...children,
          ],
        ),
      ),
    );
  }
}
