import 'package:flutter/material.dart';

import '../data/mock_data.dart' as mock_data;
import '../models/activity.dart';
import '../models/game.dart';

class QuestLogStore extends ChangeNotifier {
  final List<Activity> _activities = List.of(mock_data.activities);
  final List<GameLogEntry> _logEntries = [];
  final List<Game> _backlog = [];

  List<Activity> get activities => List.unmodifiable(_activities);
  List<GameLogEntry> get logEntries => List.unmodifiable(_logEntries);
  List<Game> get backlog => List.unmodifiable(_backlog);

  void addActivity(Activity activity) {
    _activities.insert(0, activity);
    notifyListeners();
  }

  void addLogEntry(GameLogEntry entry, Activity activity) {
    _logEntries.insert(0, entry);
    _activities.insert(0, activity);
    notifyListeners();
  }

  bool isInBacklog(String gameTitle) {
    return _backlog.any((g) => g.title == gameTitle);
  }

  void toggleBacklog(Game game) {
    final index = _backlog.indexWhere((g) => g.title == game.title);
    if (index >= 0) {
      _backlog.removeAt(index);
    } else {
      _backlog.insert(0, game);
    }
    notifyListeners();
  }
}

final questLogStore = QuestLogStore();
