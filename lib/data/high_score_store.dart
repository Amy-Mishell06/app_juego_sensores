import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class HighScoreStorageException implements Exception {
  const HighScoreStorageException();

  @override
  String toString() => 'The high score could not be saved.';
}

class HighScoreStore {
  static const String _key = 'gravity_ball_high_score';

  Future<void> _writeTail = Future<void>.value();

  Future<int> load() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getInt(_key) ?? 0;
  }

  Future<void> saveIfHigher(int score) {
    if (score < 0) {
      throw ArgumentError.value(score, 'score', 'must not be negative');
    }

    final operation = _writeTail.then((_) => _saveIfHigher(score));
    _writeTail = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return operation;
  }

  Future<void> _saveIfHigher(int score) async {
    final preferences = await SharedPreferences.getInstance();
    final current = preferences.getInt(_key) ?? 0;
    if (score <= current) return;
    final saved = await preferences.setInt(_key, score);
    if (!saved) throw const HighScoreStorageException();
  }
}
