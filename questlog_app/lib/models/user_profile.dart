import 'dart:io';

import 'package:flutter/material.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.username,
    required this.bio,
    this.avatarId = 'lulu',
    this.avatarPath,
  });

  final String name;
  final String username;
  final String bio;
  final String avatarId;
  final String? avatarPath;

  static const UserProfile defaultProfile = UserProfile(
    name: 'André Luiz',
    username: '@andreassl',
    bio: 'Zerando o backlog aos poucos. Fã de RPGs, indies e desafios de platina.',
    avatarId: 'lulu',
  );

  Map<String, dynamic> toDbMap() {
    return {
      'id': 1,
      'name': name,
      'username': username,
      'bio': bio,
      'avatar_id': avatarId,
      'avatar_path': avatarPath,
    };
  }

  factory UserProfile.fromDbMap(Map<String, dynamic> map) {
    return UserProfile(
      name: (map['name'] as String?) ?? defaultProfile.name,
      username: (map['username'] as String?) ?? defaultProfile.username,
      bio: (map['bio'] as String?) ?? defaultProfile.bio,
      avatarId: (map['avatar_id'] as String?) ?? 'lulu',
      avatarPath: map['avatar_path'] as String?,
    );
  }
}

class AvatarPreset {
  const AvatarPreset({
    required this.id,
    required this.label,
    this.assetPath,
    this.color = const Color(0xFFFF7A2F),
    this.icon = Icons.sports_esports,
  });

  final String id;
  final String label;
  final String? assetPath;
  final Color color;
  final IconData icon;
}

const List<AvatarPreset> kAvatarPresets = [
  AvatarPreset(
    id: 'lulu',
    label: 'Padrão',
    assetPath: 'assets/images/lulu.jpg',
  ),
  AvatarPreset(
    id: 'orange',
    label: 'Gamer',
    color: Color(0xFFFF7A2F),
    icon: Icons.sports_esports,
  ),
  AvatarPreset(
    id: 'blue',
    label: 'Sci-Fi',
    color: Color(0xFF38BDF8),
    icon: Icons.rocket_launch,
  ),
  AvatarPreset(
    id: 'purple',
    label: 'Indie',
    color: Color(0xFF8B5CF6),
    icon: Icons.auto_awesome,
  ),
  AvatarPreset(
    id: 'green',
    label: 'RPG',
    color: Color(0xFF10B981),
    icon: Icons.shield_outlined,
  ),
  AvatarPreset(
    id: 'red',
    label: 'Boss',
    color: Color(0xFFEF4444),
    icon: Icons.local_fire_department,
  ),
];

AvatarPreset getAvatarPreset(String avatarId) {
  for (final preset in kAvatarPresets) {
    if (preset.id == avatarId) return preset;
  }
  return kAvatarPresets.first;
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.avatarId,
    required this.radius,
    this.avatarPath,
  });

  final String avatarId;
  final String? avatarPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (avatarPath != null && avatarPath!.isNotEmpty) {
      final file = File(avatarPath!);
      if (file.existsSync()) {
        return CircleAvatar(
          radius: radius,
          backgroundImage: FileImage(file),
        );
      }
    }

    final preset = getAvatarPreset(avatarId);
    if (preset.assetPath != null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(preset.assetPath!),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: preset.color,
      child: Icon(
        preset.icon,
        color: Colors.white,
        size: radius * 0.95,
      ),
    );
  }
}