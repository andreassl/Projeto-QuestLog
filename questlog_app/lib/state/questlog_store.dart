import 'package:flutter/material.dart';

import '../data/mock_data.dart' as mock_data;
import '../models/activity.dart';

class QuestLogStore extends ChangeNotifier {
  final List<Activity> _activities = List.of(mock_data.activities);

  List<Activity> get activities => List.unmodifiable(_activities);

  void addActivity(Activity activity) {
    _activities.insert(0, activity);
    notifyListeners();
  }
}

final questLogStore = QuestLogStore();
