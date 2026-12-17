import 'package:flutter/material.dart';

import 'tokens/tokens.dart';

/// Presents a root-level sheet over the full Together shell.
///
/// The application shell re-exports this helper for existing call sites;
/// shared design-system controls can use it without depending on the app.
Future<T?> showTogetherModal<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool isDismissible = true,
  bool enableDrag = true,
}) => showModalBottomSheet<T>(
  context: Navigator.of(context, rootNavigator: true).context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  isDismissible: isDismissible,
  enableDrag: enableDrag,
  backgroundColor: Theme.of(context).colorScheme.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(TogetherRadius.sheet),
    ),
  ),
  builder: builder,
);
