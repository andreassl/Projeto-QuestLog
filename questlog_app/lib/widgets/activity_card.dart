import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/activity.dart';
import 'section_header.dart';

class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.items});

  final List<Activity> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 8),
      decoration: BoxDecoration(
        color: kCard,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const SectionHeader(
            title: 'Últimas atividades',
            action: 'Ver todas',
          ),
          const SizedBox(height: 6),
          for (final item in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minLeadingWidth: 44,
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: item.avatarColor,
                child: const Icon(Icons.person, color: Colors.white),
              ),
              title: Text(
                item.message,
                style: const TextStyle(fontSize: 15),
              ),
              subtitle: Text(
                item.time,
                style: const TextStyle(color: kTextMuted, fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right, color: kTextMuted),
            ),
        ],
      ),
    );
  }
}
