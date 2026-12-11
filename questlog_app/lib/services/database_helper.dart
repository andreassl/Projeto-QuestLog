import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/activity.dart';
import '../models/custom_list.dart';
import '../models/game.dart';
import '../models/user_profile.dart';

typedef FavoritesMap = Map<int, Game>;

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'questlog_local.db');

    return openDatabase(
      path,
      version: 5,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE backlog (
            title TEXT PRIMARY KEY,
            color_value INTEGER NOT NULL,
            trending INTEGER NOT NULL,
            genre TEXT NOT NULL,
            studio TEXT NOT NULL,
            release_year INTEGER NOT NULL,
            rating REAL NOT NULL,
            synopsis TEXT NOT NULL,
            platforms TEXT NOT NULL,
            steam_app_id INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE activities (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            message TEXT NOT NULL,
            time TEXT NOT NULL,
            avatar_color INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE favorites (
            slot_index INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            color_value INTEGER NOT NULL,
            trending INTEGER NOT NULL,
            genre TEXT NOT NULL,
            studio TEXT NOT NULL,
            release_year INTEGER NOT NULL,
            rating REAL NOT NULL,
            synopsis TEXT NOT NULL,
            platforms TEXT NOT NULL,
            steam_app_id INTEGER
          )
        ''');

        await _createLogEntriesTable(db);
        await _createUserProfileTable(db);
        await _createCustomListsTable(db);
        await _createSessionTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE backlog ADD COLUMN steam_app_id INTEGER',
          );
          await db.execute(
            'ALTER TABLE favorites ADD COLUMN steam_app_id INTEGER',
          );
        }
        if (oldVersion < 3) {
          await _createLogEntriesTable(db);
        }
        if (oldVersion < 4) {
          await _createUserProfileTable(db);
        } else if (oldVersion < 5) {
          await db.execute(
            'ALTER TABLE user_profile ADD COLUMN avatar_path TEXT',
          );
        }
        if (oldVersion < 5) {
          await _createCustomListsTable(db);
          await _createSessionTable(db);
        }
      },
    );
  }

  Future<void> _createLogEntriesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS log_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        game_title TEXT NOT NULL,
        status TEXT NOT NULL,
        platform TEXT NOT NULL,
        rating INTEGER NOT NULL,
        review_text TEXT NOT NULL,
        date_iso TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createUserProfileTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_profile (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        username TEXT NOT NULL,
        bio TEXT NOT NULL,
        avatar_id TEXT NOT NULL,
        avatar_path TEXT
      )
    ''');
  }

  Future<void> _createCustomListsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_lists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        game_titles TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createSessionTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_session (
        id INTEGER PRIMARY KEY,
        is_logged_in INTEGER NOT NULL,
        email TEXT
      )
    ''');
  }

  // --- SESSÃO DE LOGIN ---

  Future<bool> getIsLoggedIn() async {
    final db = await database;
    final rows = await db.query('app_session', where: 'id = ?', whereArgs: [1]);
    if (rows.isEmpty) return false;
    return (rows.first['is_logged_in'] as int? ?? 0) == 1;
  }

  Future<String?> getSessionEmail() async {
    final db = await database;
    final rows = await db.query('app_session', where: 'id = ?', whereArgs: [1]);
    if (rows.isEmpty) return null;
    return rows.first['email'] as String?;
  }

  Future<void> saveSession({required bool isLoggedIn, String? email}) async {
    final db = await database;
    await db.insert(
      'app_session',
      {
        'id': 1,
        'is_logged_in': isLoggedIn ? 1 : 0,
        'email': email,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- PERFIL DO USUÁRIO ---

  Future<UserProfile?> getUserProfile() async {
    final db = await database;
    final rows = await db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: [1],
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromDbMap(rows.first);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final db = await database;
    await db.insert(
      'user_profile',
      profile.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- BACKLOG ---

  Future<List<Game>> getBacklog() async {
    final db = await database;
    final rows = await db.query('backlog');
    return rows.map(Game.fromDbMap).toList();
  }

  Future<void> insertBacklog(Game game) async {
    final db = await database;
    await db.insert(
      'backlog',
      game.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteBacklog(String title) async {
    final db = await database;
    await db.delete('backlog', where: 'title = ?', whereArgs: [title]);
  }

  // --- ATIVIDADES ---

  Future<List<Activity>> getActivities() async {
    final db = await database;
    final rows = await db.query('activities', orderBy: 'id DESC');
    return rows
        .map(
          (row) => Activity(
            row['message'] as String,
            row['time'] as String,
            Color(row['avatar_color'] as int),
          ),
        )
        .toList();
  }

  Future<void> insertActivity(Activity activity) async {
    final db = await database;
    await db.insert('activities', {
      'message': activity.message,
      'time': activity.time,
      'avatar_color': activity.avatarColor.toARGB32(),
    });
  }

  // --- REVIEWS / LOG ENTRIES ---

  Future<List<GameLogEntry>> getLogEntries() async {
    final db = await database;
    final rows = await db.query('log_entries', orderBy: 'id DESC');
    return rows
        .map(
          (row) => GameLogEntry(
            id: row['id'] as int?,
            gameTitle: row['game_title'] as String,
            status: row['status'] as String,
            platform: row['platform'] as String,
            rating: row['rating'] as int,
            reviewText: row['review_text'] as String,
            date: DateTime.parse(row['date_iso'] as String),
          ),
        )
        .toList();
  }

  Future<int> insertLogEntry(GameLogEntry entry) async {
    final db = await database;
    return db.insert('log_entries', {
      'game_title': entry.gameTitle,
      'status': entry.status,
      'platform': entry.platform,
      'rating': entry.rating,
      'review_text': entry.reviewText,
      'date_iso': entry.date.toIso8601String(),
    });
  }

  Future<void> deleteLogEntry(int id) async {
    final db = await database;
    await db.delete('log_entries', where: 'id = ?', whereArgs: [id]);
  }

  // --- TOP 4 FAVORITOS ---

  Future<FavoritesMap> getFavorites() async {
    final db = await database;
    final rows = await db.query('favorites', orderBy: 'slot_index ASC');
    final FavoritesMap map = {};
    for (final row in rows) {
      map[row['slot_index'] as int] = Game.fromDbMap(row);
    }
    return map;
  }

  Future<void> saveFavorite(int slotIndex, Game game) async {
    final db = await database;
    final data = game.toDbMap()..['slot_index'] = slotIndex;
    await db.insert(
      'favorites',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- LISTAS PERSONALIZADAS ---

  Future<List<CustomGameList>> getCustomLists() async {
    final db = await database;
    final rows = await db.query('custom_lists', orderBy: 'id ASC');
    return rows.map(CustomGameList.fromDbMap).toList();
  }

  Future<int> insertCustomList(CustomGameList list) async {
    final db = await database;
    return db.insert('custom_lists', {
      'title': list.title,
      'subtitle': list.subtitle,
      'icon_key': list.iconKey,
      'game_titles': list.gameTitles.join('|'),
    });
  }

  Future<void> updateCustomList(CustomGameList list) async {
    if (list.id == null) return;
    final db = await database;
    await db.update(
      'custom_lists',
      {
        'title': list.title,
        'subtitle': list.subtitle,
        'icon_key': list.iconKey,
        'game_titles': list.gameTitles.join('|'),
      },
      where: 'id = ?',
      whereArgs: [list.id],
    );
  }

  Future<void> deleteCustomList(int id) async {
    final db = await database;
    await db.delete('custom_lists', where: 'id = ?', whereArgs: [id]);
  }
}