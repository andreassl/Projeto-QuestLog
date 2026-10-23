import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../models/game.dart';

const activities = <Activity>[
  Activity(
    'Alice deu 5 estrelas para Hades II',
    'há 12 min',
    Color(0xFF8EC8E8),
  ),
  Activity(
    'Marcus adicionou Blue Prince à lista de espera',
    'há 48 min',
    Color(0xFFE9D92E),
  ),
  Activity(
    'Robin avaliou Clair Obscur',
    'há 2 h',
    Color(0xFFC3A9F2),
  ),
];

const trendingGames = <Game>[
  Game('Hades II', Color(0xFF145C4D), trending: true),
  Game('Blue Prince', Color(0xFF174160)),
  Game('Neva', Color(0xFFA6C7D5)),
  Game('Clair Obscur', Color(0xFF55415D)),
];
