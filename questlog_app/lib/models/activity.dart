import 'package:flutter/material.dart';

class Activity {
  const Activity(this.message, this.time, this.avatarColor);

  final String message;
  final String time;
  final Color avatarColor;
}

class GameLogEntry {
  const GameLogEntry({
    this.id,
    required this.gameTitle,
    required this.status,
    required this.platform,
    required this.rating,
    required this.reviewText,
    required this.date,
  });

  final int? id;
  final String gameTitle;
  final String status;
  final String platform;
  final int rating;
  final String reviewText;
  final DateTime date;

  GameLogEntry copyWith({int? id}) {
    return GameLogEntry(
      id: id ?? this.id,
      gameTitle: gameTitle,
      status: status,
      platform: platform,
      rating: rating,
      reviewText: reviewText,
      date: date,
    );
  }
}