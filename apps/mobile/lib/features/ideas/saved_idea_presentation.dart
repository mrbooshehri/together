import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../domain/saved_idea.dart';

String savedIdeaTypeLabel(SavedIdeaType type) => switch (type) {
  SavedIdeaType.gift => 'Gift',
  SavedIdeaType.activity => 'Activity',
  SavedIdeaType.message => 'Message',
  SavedIdeaType.other => 'Other',
};

IconData savedIdeaTypeIcon(SavedIdeaType type) => switch (type) {
  SavedIdeaType.gift => Icons.card_giftcard_outlined,
  SavedIdeaType.activity => Icons.calendar_month_outlined,
  SavedIdeaType.message => Icons.mode_comment_outlined,
  SavedIdeaType.other => Icons.lightbulb_outline_rounded,
};

Color savedIdeaTypeColor(SavedIdeaType type) => switch (type) {
  SavedIdeaType.gift => TogetherColors.insightsRomance,
  SavedIdeaType.activity => TogetherColors.blue,
  SavedIdeaType.message => TogetherColors.sage,
  SavedIdeaType.other => TogetherColors.cream,
};

String savedIdeaTitleHint(SavedIdeaType type) => switch (type) {
  SavedIdeaType.gift => 'For example, a thoughtful gift',
  SavedIdeaType.activity => 'For example, a pottery class',
  SavedIdeaType.message => 'For example, a note for later',
  SavedIdeaType.other => 'For example, something to revisit',
};

String savedIdeaNotesHint(SavedIdeaType type) => switch (type) {
  SavedIdeaType.gift ||
  SavedIdeaType.activity => 'What would make it meaningful?',
  SavedIdeaType.message => 'Words, memories, or details to include',
  SavedIdeaType.other => 'Add a few details for later',
};
