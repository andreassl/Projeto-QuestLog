import 'package:flutter/material.dart';

class Game {
  const Game(this.title, this.color, {this.trending = false});

  final String title;
  final Color color;
  final bool trending;
}
