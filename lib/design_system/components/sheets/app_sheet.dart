import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../tokens/breakpoints.dart';
import '../../tokens/radii.dart';

/// Generic modal surface. On phones it presents as a draggable bottom sheet; on
/// tablet/desktop it centers as a dialog. One helper for every editor/form so
/// modal UX is consistent and responsive across the CMS.
abstract final class AppSheet {
  AppSheet._();

  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool isScrollControlled = true,
  }) {
    if (context.isPhone) {
      return showModalBottomSheet<T>(
        context: context,
        isScrollControlled: isScrollControlled,
        useSafeArea: true,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: builder(context),
        ),
      );
    }

    return showDialog<T>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: Radii.all(Radii.xl)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: Breakpoints.maxReadableWidth,
            maxHeight: 720,
          ),
          child: builder(context),
        ),
      ),
    );
  }
}
