import 'package:flutter/material.dart';

class Game {
  const Game(
    this.title,
    this.color, {
    this.trending = false,
    this.genre = 'Aventura',
    this.studio = 'Estúdio Independente',
    this.releaseYear = 2025,
    this.rating = 4.5,
    this.synopsis =
        'Acompanhe seu progresso, salve no backlog e compartilhe sua avaliação no QuestLog.',
    this.platforms = const ['PC', 'PlayStation', 'Xbox'],
    this.steamAppId,
  });

  final String title;
  final Color color;
  final bool trending;
  final String genre;
  final String studio;
  final int releaseYear;
  final double rating;
  final String synopsis;
  final List<String> platforms;
  final int? steamAppId;

  String? get coverUrl => steamAppId == null
      ? null
      : 'https://cdn.cloudflare.steamstatic.com/steam/apps/$steamAppId/library_600x900.jpg';

  String? get headerUrl => steamAppId == null
      ? null
      : 'https://cdn.cloudflare.steamstatic.com/steam/apps/$steamAppId/header.jpg';

  Map<String, dynamic> toDbMap() {
    return {
      'title': title,
      'color_value': color.toARGB32(),
      'trending': trending ? 1 : 0,
      'genre': genre,
      'studio': studio,
      'release_year': releaseYear,
      'rating': rating,
      'synopsis': synopsis,
      'platforms': platforms.join('|'),
      'steam_app_id': steamAppId,
    };
  }

  factory Game.fromDbMap(Map<String, dynamic> map) {
    final rawPlatforms = (map['platforms'] as String?) ?? '';
    return Game(
      map['title'] as String,
      Color(map['color_value'] as int),
      trending: (map['trending'] as int? ?? 0) == 1,
      genre: (map['genre'] as String?) ?? 'Aventura',
      studio: (map['studio'] as String?) ?? 'Estúdio Independente',
      releaseYear: (map['release_year'] as int?) ?? 2025,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      synopsis: (map['synopsis'] as String?) ??
          'Acompanhe seu progresso e compartilhe sua avaliação no QuestLog.',
      platforms:
          rawPlatforms.isEmpty ? const ['PC'] : rawPlatforms.split('|'),
      steamAppId: map['steam_app_id'] as int?,
    );
  }
}