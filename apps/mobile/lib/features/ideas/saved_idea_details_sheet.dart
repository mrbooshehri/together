import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../domain/saved_idea.dart';
import 'saved_idea_presentation.dart';

enum SavedIdeaDetailsAction { edit, delete }

class SavedIdeaDetailsSheet extends StatelessWidget {
  const SavedIdeaDetailsSheet({super.key, required this.idea});

  final SavedIdea idea;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = savedIdeaTypeColor(idea.type);
    final surface = theme.brightness == Brightness.dark
        ? TogetherColors.darkSurface
        : theme.colorScheme.surface;
    final categorySurface = Color.alphaBlend(
      base.withValues(alpha: .24),
      surface,
    );
    return LayoutBuilder(
      builder: (context, constraints) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: constraints.maxHeight),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    TogetherSpacing.x24,
                    TogetherSpacing.x8,
                    TogetherSpacing.x24,
                    TogetherSpacing.x16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Spacer(),
                          IconButton.filledTonal(
                            key: const ValueKey('idea-details-close'),
                            tooltip: 'Close',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: categorySurface,
                          borderRadius: BorderRadius.circular(
                            TogetherRadius.medium,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(savedIdeaTypeIcon(idea.type), size: 25),
                      ),
                      const SizedBox(height: TogetherSpacing.x16),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          decoration: BoxDecoration(
                            color: categorySurface,
                            borderRadius: BorderRadius.circular(
                              TogetherRadius.pill,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: TogetherSpacing.x12,
                            vertical: TogetherSpacing.x8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(savedIdeaTypeIcon(idea.type), size: 16),
                              const SizedBox(width: TogetherSpacing.x8),
                              Text(savedIdeaTypeLabel(idea.type)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: TogetherSpacing.x12),
                      Text(
                        idea.title,
                        key: const ValueKey('idea-details-title'),
                        style: theme.textTheme.headlineSmall,
                      ),
                      if (idea.description != null) ...[
                        const SizedBox(height: TogetherSpacing.x24),
                        TogetherCard(
                          key: const ValueKey('idea-details-notes'),
                          padding: const EdgeInsets.all(TogetherSpacing.x16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Personal notes',
                                style: theme.textTheme.labelLarge,
                              ),
                              const SizedBox(height: TogetherSpacing.x8),
                              Text(idea.description!),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  TogetherSpacing.x24,
                  TogetherSpacing.x8,
                  TogetherSpacing.x24,
                  TogetherSpacing.x16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TogetherButton(
                      key: const ValueKey('idea-details-edit'),
                      label: 'Edit idea',
                      fullWidth: true,
                      onPressed: () =>
                          Navigator.pop(context, SavedIdeaDetailsAction.edit),
                    ),
                    const SizedBox(height: TogetherSpacing.x8),
                    Divider(color: theme.extension<TogetherPalette>()!.border),
                    TogetherButton(
                      key: const ValueKey('idea-details-delete'),
                      label: 'Delete idea',
                      variant: TogetherButtonVariant.text,
                      fullWidth: true,
                      onPressed: () =>
                          Navigator.pop(context, SavedIdeaDetailsAction.delete),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
