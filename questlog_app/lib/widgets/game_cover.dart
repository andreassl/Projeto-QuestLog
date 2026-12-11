import 'package:flutter/material.dart';

import '../models/game.dart';

class GameCover extends StatelessWidget {
  const GameCover({
    super.key,
    required this.game,
    this.iconSize = 28,
    this.showFallbackIcon = true,
  });

  final Game game;
  final double iconSize;
  final bool showFallbackIcon;

  Widget _buildFallback() {
    return ColoredBox(
      color: game.color,
      child: showFallbackIcon
          ? Center(
              child: Icon(
                Icons.videogame_asset_outlined,
                color: Colors.white70,
                size: iconSize,
              ),
            )
          : const SizedBox.expand(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryUrl = game.coverUrl;
    final secondaryUrl = game.headerUrl;

    if (primaryUrl == null) {
      return _buildFallback();
    }

    return Image.network(
      primaryUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return ColoredBox(color: game.color);
      },
      errorBuilder: (context, error, stackTrace) {
        if (secondaryUrl == null) return _buildFallback();
        return Image.network(
          secondaryUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildFallback(),
        );
      },
    );
  }
}