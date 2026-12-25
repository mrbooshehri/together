import 'package:flutter/material.dart';

import 'components/modal_components.dart';
import 'tokens/tokens.dart';

/// Presents a root-level dialog over the full Together shell.
Future<T?> showTogetherDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showDialog<T>(
  context: Navigator.of(context, rootNavigator: true).context,
  useRootNavigator: true,
  barrierDismissible: barrierDismissible,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: builder,
);

/// Presents the shared centered confirmation and returns true only when the
/// confirm action is chosen, false for the safe action, and null on dismissal.
Future<bool?> showTogetherConfirmation(
  BuildContext context, {
  required String title,
  required String description,
  required String safeLabel,
  required String confirmLabel,
  bool destructive = false,
  bool barrierDismissible = true,
  Key? safeActionKey,
  Key? confirmActionKey,
}) => showTogetherDialog<bool>(
  context,
  barrierDismissible: barrierDismissible,
  builder: (dialogContext) => TogetherConfirmationDialog(
    title: title,
    description: description,
    safeLabel: safeLabel,
    confirmLabel: confirmLabel,
    destructive: destructive,
    safeActionKey: safeActionKey,
    confirmActionKey: confirmActionKey,
    onSafe: () => Navigator.of(dialogContext).pop(false),
    onConfirm: () => Navigator.of(dialogContext).pop(true),
  ),
);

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
  sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  showDragHandle: true,
  isDismissible: isDismissible,
  enableDrag: enableDrag,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(TogetherRadius.sheet),
    ),
  ),
  builder: builder,
);
