import 'package:flutter/material.dart';

import '../tokens/tokens.dart';
import 'components.dart';

/// A single, centered surface for an interruptive user confirmation.
///
/// The caller owns the root dialog route and typed result. This component
/// supplies the shared content hierarchy and safe-first responsive actions.
class TogetherConfirmationDialog extends StatelessWidget {
  const TogetherConfirmationDialog({
    super.key,
    required this.title,
    required this.description,
    required this.safeLabel,
    required this.confirmLabel,
    required this.onSafe,
    required this.onConfirm,
    this.destructive = false,
    this.safeActionKey,
    this.confirmActionKey,
  });

  final String title;
  final String description;
  final String safeLabel;
  final String confirmLabel;
  final VoidCallback onSafe;
  final VoidCallback onConfirm;
  final bool destructive;
  final Key? safeActionKey;
  final Key? confirmActionKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final stacked =
        screenWidth < 400 || MediaQuery.textScalerOf(context).scale(14) > 18;
    final safe = TogetherButton(
      key: safeActionKey ?? const ValueKey('confirmation-safe-action'),
      label: safeLabel,
      variant: TogetherButtonVariant.secondary,
      fullWidth: stacked,
      onPressed: onSafe,
    );
    final confirm = TogetherButton(
      key: confirmActionKey ?? const ValueKey('confirmation-primary-action'),
      label: confirmLabel,
      variant: destructive
          ? TogetherButtonVariant.destructive
          : TogetherButtonVariant.primary,
      fullWidth: stacked,
      onPressed: onConfirm,
    );

    return Dialog(
      key: const ValueKey('together-confirmation-dialog'),
      backgroundColor: theme.colorScheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TogetherRadius.large),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(TogetherSpacing.x24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          key: const ValueKey('confirmation-title'),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: TogetherSpacing.x12),
                      Text(
                        description,
                        key: const ValueKey('confirmation-description'),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: TogetherSpacing.x24),
              if (stacked)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    safe,
                    const SizedBox(height: TogetherSpacing.x8),
                    confirm,
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: safe),
                    const SizedBox(width: TogetherSpacing.x8),
                    Expanded(child: confirm),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
