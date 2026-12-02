import 'package:block_voluntariado/core/app_database.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:sqflite/sqflite.dart';

class VolunteeringDao {
  final AppDatabase appDatabase;
  final SessionManager? sessionManager;

  VolunteeringDao({required this.appDatabase, this.sessionManager});

  int get _currentUserId => sessionManager?.current?.userId ?? 0;

  Future<List<Volunteering>> getCachedConvocatorias() async {
    final db = await appDatabase.database;
    final rows = await db.query('convocatorias', orderBy: 'id DESC');
    return rows.map(Volunteering.fromDbMap).toList();
  }

  Future<void> replaceConvocatorias(List<Volunteering> items) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete('convocatorias');
      for (final item in items) {
        await txn.insert(
          'convocatorias',
          item.toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> upsertConvocatoria(Volunteering item) async {
    final db = await appDatabase.database;
    await db.insert(
      'convocatorias',
      item.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Set<int>> getFavoriteIds() async {
    final db = await appDatabase.database;
    final uid = _currentUserId;
    if (uid > 0) {
      final rows = await db.query(
        'user_favorites',
        where: 'user_id = ?',
        whereArgs: [uid],
      );
      if (rows.isNotEmpty) {
        return rows.map((row) => (row['convocatoria_id'] as num).toInt()).toSet();
      }
      // Migrate any legacy un-scoped favorites saved before user_favorites existed
      final legacyRows = await db.query('favorites');
      if (legacyRows.isNotEmpty) {
        final legacyIds =
            legacyRows.map((row) => (row['id'] as num).toInt()).toSet();
        await db.transaction((txn) async {
          for (final id in legacyIds) {
            await txn.insert(
              'user_favorites',
              {'user_id': uid, 'convocatoria_id': id},
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
          }
          await txn.delete('favorites');
        });
        return legacyIds;
      }
      return <int>{};
    }

    final rows = await db.query('favorites');
    return rows.map((row) => (row['id'] as num).toInt()).toSet();
  }

  Future<void> addFavorite(int id) async {
    final db = await appDatabase.database;
    final uid = _currentUserId;
    if (uid > 0) {
      await db.insert(
        'user_favorites',
        {'user_id': uid, 'convocatoria_id': id},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      return;
    }
    await db.insert(
      'favorites',
      {'id': id},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFavorite(int id) async {
    final db = await appDatabase.database;
    final uid = _currentUserId;
    if (uid > 0) {
      await db.delete(
        'user_favorites',
        where: 'user_id = ? AND convocatoria_id = ?',
        whereArgs: [uid, id],
      );
      return;
    }
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }
}
