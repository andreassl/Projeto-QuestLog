import 'package:flutter/material.dart';

class CustomGameList {
  const CustomGameList({
    this.id,
    required this.title,
    required this.subtitle,
    required this.iconKey,
    required this.gameTitles,
  });

  final int? id;
  final String title;
  final String subtitle;
  final String iconKey;
  final List<String> gameTitles;

  IconData get icon => iconForListKey(iconKey);

  CustomGameList copyWith({
    int? id,
    String? title,
    String? subtitle,
    String? iconKey,
    List<String>? gameTitles,
  }) {
    return CustomGameList(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      iconKey: iconKey ?? this.iconKey,
      gameTitles: gameTitles ?? this.gameTitles,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'subtitle': subtitle,
      'icon_key': iconKey,
      'game_titles': gameTitles.join('|'),
    };
  }

  factory CustomGameList.fromDbMap(Map<String, dynamic> map) {
    final rawTitles = (map['game_titles'] as String?) ?? '';
    return CustomGameList(
      id: map['id'] as int?,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String,
      iconKey: (map['icon_key'] as String?) ?? 'stars',
      gameTitles: rawTitles.isEmpty
          ? const []
          : rawTitles.split('|').where((t) => t.isNotEmpty).toList(),
    );
  }
}

class ListIconOption {
  const ListIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

const List<ListIconOption> kListIconOptions = [
  ListIconOption(key: 'stars', label: 'Indies', icon: Icons.auto_awesome),
  ListIconOption(
    key: 'trophy',
    label: 'Platina',
    icon: Icons.emoji_events_outlined,
  ),
  ListIconOption(key: 'groups', label: 'Co-op', icon: Icons.groups_outlined),
  ListIconOption(key: 'heart', label: 'Favoritos', icon: Icons.favorite_border),
  ListIconOption(key: 'bolt', label: 'Ação', icon: Icons.bolt),
  ListIconOption(
    key: 'bookmark',
    label: 'Coleção',
    icon: Icons.bookmark_border,
  ),
];

IconData iconForListKey(String key) {
  for (final option in kListIconOptions) {
    if (option.key == key) return option.icon;
  }
  return Icons.auto_awesome;
}