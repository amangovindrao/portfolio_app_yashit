import 'package:flutter/widgets.dart';

import '../../design_system/tokens/spacing.dart';

/// Fluent widget modifiers that keep build methods readable without external
/// styling packages.
extension WidgetX on Widget {
  Widget paddingAll(double value) =>
      Padding(padding: EdgeInsets.all(value), child: this);

  Widget paddingSymmetric({double h = 0, double v = 0}) => Padding(
    padding: EdgeInsets.symmetric(horizontal: h, vertical: v),
    child: this,
  );

  Widget get center => Center(child: this);

  Widget expanded([int flex = 1]) => Expanded(flex: flex, child: this);

  Widget sliverBox() => SliverToBoxAdapter(child: this);
}

/// Convenient fixed gaps for use inside Rows/Columns.
extension GapX on num {
  Widget get hGap => SizedBox(width: toDouble());
  Widget get vGap => SizedBox(height: toDouble());
}

/// Common, token-aligned gaps.
abstract final class Gaps {
  Gaps._();
  static const SizedBox xs = SizedBox(height: Spacing.xs, width: Spacing.xs);
  static const SizedBox sm = SizedBox(height: Spacing.sm, width: Spacing.sm);
  static const SizedBox md = SizedBox(height: Spacing.md, width: Spacing.md);
  static const SizedBox lg = SizedBox(height: Spacing.lg, width: Spacing.lg);
  static const SizedBox xl = SizedBox(height: Spacing.xl, width: Spacing.xl);
}
