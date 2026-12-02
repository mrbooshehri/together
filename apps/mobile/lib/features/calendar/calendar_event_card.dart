import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../design_system/design_system.dart';
import 'calendar_category.dart';

class CalendarEventCard extends StatelessWidget {
  const CalendarEventCard({
    super.key,
    required this.title,
    required this.date,
    required this.time,
    required this.category,
    required this.onTap,
  });

  final String title;
  final String time;
  final String category;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TogetherCard(
    onTap: onTap,
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        Container(
          width: 52,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                DateFormat('MMM').format(date).toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              Text(
                date.day.toString(),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              Text(time),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '• ',
                      style: TextStyle(
                        color: CalendarCategory.fromLabel(category).color,
                      ),
                    ),
                    TextSpan(text: category),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
