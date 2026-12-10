import 'package:flutter/material.dart';

class Activity {
  const Activity(this.message, this.time, this.avatarColor);

  final String message;
  final String time;
  final Color avatarColor;
}

class GameLogEntry {
  const GameLogEntry({
    required this.gameTitle,
    required this.status,
    required this.platform,
    required this.rating,
    required this.reviewText,
    required this.date,
  });

  final String gameTitle;
  final String status;
  final String platform;
  final int rating;
  final String reviewText;
  final DateTime date;
}
