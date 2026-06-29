import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../core/constants/app_constants.dart';
import '../design_system/theme/app_theme.dart';
import '../design_system/tokens/breakpoints.dart';
import '../l10n/generated/app_localizations.dart';
import 'providers/settings_provider.dart';
import 'providers/theme_provider.dart';

/// Root application widget. Wires the data-driven theme engine, router,
/// localization (en/hi/es) and the accessibility preferences (text scaling,
/// reduced motion, high contrast) — all reactive via Riverpod.
class PortfolioOsApp extends ConsumerWidget {
  const PortfolioOsApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variant = ref.watch(themeControllerProvider);
    final settings = ref.watch(settingsProvider);
    var themeData = AppTheme.fromVariant(variant);
    if (settings.highContrast) {
      themeData = _withHighContrast(themeData);
    }

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: themeData,
      darkTheme: themeData,
      locale: settings.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final adjusted = mq.copyWith(
          textScaler: TextScaler.linear(settings.textScale),
          disableAnimations: settings.reducedMotion || mq.disableAnimations,
          highContrast: settings.highContrast || mq.highContrast,
        );
        return MediaQuery(
          data: adjusted,
          child: ResponsiveBreakpoints.builder(
            child: child!,
            breakpoints: const [
              Breakpoint(start: 0, end: Breakpoints.largePhone, name: MOBILE),
              Breakpoint(
                start: Breakpoints.largePhone + 1,
                end: Breakpoints.tablet,
                name: 'LARGE_MOBILE',
              ),
              Breakpoint(
                start: Breakpoints.tablet + 1,
                end: Breakpoints.desktop,
                name: TABLET,
              ),
              Breakpoint(
                start: Breakpoints.desktop + 1,
                end: Breakpoints.ultraWide,
                name: DESKTOP,
              ),
              Breakpoint(
                start: Breakpoints.ultraWide + 1,
                end: double.infinity,
                name: '4K',
              ),
            ],
          ),
        );
      },
    );
  }

  /// Boosts contrast for the high-contrast accessibility mode by maximizing
  /// foreground/background separation and outline visibility.
  ThemeData _withHighContrast(ThemeData base) {
    final isDark = base.brightness == Brightness.dark;
    final fg = isDark ? Colors.white : Colors.black;
    final scheme = base.colorScheme.copyWith(
      onSurface: fg,
      outline: fg.withValues(alpha: 0.7),
    );
    return base.copyWith(
      colorScheme: scheme,
      dividerColor: fg.withValues(alpha: 0.5),
      textTheme: base.textTheme.apply(bodyColor: fg, displayColor: fg),
    );
  }
}
