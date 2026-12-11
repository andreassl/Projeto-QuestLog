import 'package:flutter/material.dart';

import '../data/mock_data.dart' as mock_data;
import '../models/activity.dart';
import '../models/custom_list.dart';
import '../models/game.dart';
import '../models/user_profile.dart';
import '../services/database_helper.dart';

class QuestLogStore extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  bool _isLoggedIn = false;
  String? _sessionEmail;
  UserProfile _userProfile = UserProfile.defaultProfile;
  List<Activity> _activities = List.of(mock_data.activities);
  List<GameLogEntry> _logEntries = [];
  List<Game> _backlog = [];
  List<Game> _favorites = mock_data.allGames.take(4).toList();
  List<CustomGameList> _customLists = [];

  bool get isLoggedIn => _isLoggedIn;
  String? get sessionEmail => _sessionEmail;
  UserProfile get userProfile => _userProfile;
  List<Activity> get activities => List.unmodifiable(_activities);
  List<GameLogEntry> get logEntries => List.unmodifiable(_logEntries);
  List<Game> get backlog => List.unmodifiable(_backlog);
  List<Game> get favorites => List.unmodifiable(_favorites);
  List<CustomGameList> get customLists => List.unmodifiable(_customLists);

  Game? findGameByTitle(String title) {
    final lower = title.toLowerCase();
    for (final game in mock_data.allGames) {
      if (game.title.toLowerCase() == lower) return game;
    }
    return null;
  }

  Game _enrichWithCatalog(Game game) {
    if (game.steamAppId != null) return game;
    return findGameByTitle(game.title) ?? game;
  }

  Future<void> init() async {
    _isLoggedIn = await _db.getIsLoggedIn();
    _sessionEmail = await _db.getSessionEmail();

    final savedProfile = await _db.getUserProfile();
    if (savedProfile != null) {
      _userProfile = savedProfile;
    }

    final savedBacklog = await _db.getBacklog();
    _backlog = savedBacklog.map(_enrichWithCatalog).toList();

    _logEntries = await _db.getLogEntries();

    final savedActivities = await _db.getActivities();
    if (savedActivities.isEmpty) {
      for (final item in mock_data.activities.reversed) {
        await _db.insertActivity(item);
      }
      _activities = List.of(mock_data.activities);
    } else {
      _activities = savedActivities;
    }

    final savedFavorites = await _db.getFavorites();
    if (savedFavorites.isNotEmpty) {
      final updated = List<Game>.of(_favorites);
      savedFavorites.forEach((slot, game) {
        if (slot >= 0 && slot < updated.length) {
          updated[slot] = _enrichWithCatalog(game);
        }
      });
      _favorites = updated;
    }

    final savedLists = await _db.getCustomLists();
    if (savedLists.isEmpty) {
      const defaults = [
        CustomGameList(
          title: 'Melhores Indies',
          subtitle: 'Obras-primas feitas por estúdios pequenos',
          iconKey: 'stars',
          gameTitles: ['Hades II', 'Hollow Knight', 'Celeste', 'Stardew Valley'],
        ),
        CustomGameList(
          title: 'Para Platinar em 2026',
          subtitle: 'Meta de 100% nas conquistas',
          iconKey: 'trophy',
          gameTitles: ['Elden Ring', 'Persona 5 Royal', 'Sekiro: Shadows Die Twice'],
        ),
        CustomGameList(
          title: 'Para Jogar em Call',
          subtitle: 'Jogos viciantes para comentar com a galera',
          iconKey: 'groups',
          gameTitles: ['Rocket League', 'Balatro', 'Baldur\'s Gate 3'],
        ),
      ];
      final created = <CustomGameList>[];
      for (final list in defaults) {
        final id = await _db.insertCustomList(list);
        created.add(list.copyWith(id: id));
      }
      _customLists = created;
    } else {
      _customLists = savedLists;
    }

    notifyListeners();
  }

  // --- SESSÃO ---

  Future<void> login(String email) async {
    _isLoggedIn = true;
    _sessionEmail = email.trim();
    notifyListeners();
    await _db.saveSession(isLoggedIn: true, email: _sessionEmail);
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    notifyListeners();
    await _db.saveSession(isLoggedIn: false, email: _sessionEmail);
  }

  // --- PERFIL ---

  Future<void> updateUserProfile(UserProfile profile) async {
    _userProfile = profile;
    notifyListeners();
    await _db.saveUserProfile(profile);
  }

  // --- ATIVIDADES E REVIEWS ---

  Future<void> addActivity(Activity activity) async {
    _activities.insert(0, activity);
    notifyListeners();
    await _db.insertActivity(activity);
  }

  Future<void> addLogEntry(GameLogEntry entry, Activity activity) async {
    final insertedId = await _db.insertLogEntry(entry);
    _logEntries.insert(0, entry.copyWith(id: insertedId));
    _activities.insert(0, activity);
    notifyListeners();
    await _db.insertActivity(activity);
  }

  Future<void> deleteLogEntry(int id) async {
    _logEntries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _db.deleteLogEntry(id);
  }

  List<GameLogEntry> reviewsForGame(String gameTitle) {
    final lower = gameTitle.toLowerCase();
    return _logEntries
        .where((e) => e.gameTitle.toLowerCase() == lower)
        .toList();
  }

  // --- BACKLOG ---

  bool isInBacklog(String gameTitle) {
    return _backlog.any((g) => g.title == gameTitle);
  }

  Future<void> toggleBacklog(Game game) async {
    final index = _backlog.indexWhere((g) => g.title == game.title);
    if (index >= 0) {
      _backlog.removeAt(index);
      notifyListeners();
      await _db.deleteBacklog(game.title);
    } else {
      _backlog.insert(0, game);
      notifyListeners();
      await _db.insertBacklog(game);
    }
  }

  // --- FAVORITOS ---

  Future<void> setFavorite(int slotIndex, Game game) async {
    if (slotIndex < 0 || slotIndex >= _favorites.length) return;
    final updated = List<Game>.of(_favorites);
    updated[slotIndex] = game;
    _favorites = updated;
    notifyListeners();
    await _db.saveFavorite(slotIndex, game);
  }

  // --- LISTAS PERSONALIZADAS ---

  Future<void> createCustomList({
    required String title,
    required String subtitle,
    required String iconKey,
  }) async {
    final newList = CustomGameList(
      title: title,
      subtitle: subtitle,
      iconKey: iconKey,
      gameTitles: const [],
    );
    final id = await _db.insertCustomList(newList);
    _customLists = [..._customLists, newList.copyWith(id: id)];
    notifyListeners();
  }

  Future<void> deleteCustomList(int id) async {
    _customLists = _customLists.where((l) => l.id != id).toList();
    notifyListeners();
    await _db.deleteCustomList(id);
  }

  Future<void> toggleGameInList(int listId, String gameTitle) async {
    final index = _customLists.indexWhere((l) => l.id == listId);
    if (index < 0) return;

    final current = _customLists[index];
    final titles = List<String>.of(current.gameTitles);
    if (titles.contains(gameTitle)) {
      titles.remove(gameTitle);
    } else {
      titles.insert(0, gameTitle);
    }

    final updated = current.copyWith(gameTitles: titles);
    final nextLists = List<CustomGameList>.of(_customLists);
    nextLists[index] = updated;
    _customLists = nextLists;
    notifyListeners();
    await _db.updateCustomList(updated);
  }
}

final questLogStore = QuestLogStore();