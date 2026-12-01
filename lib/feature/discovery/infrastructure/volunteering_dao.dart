import 'package:block_voluntariado/core/app_database.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:sqflite/sqflite.dart';

class VolunteeringDao {
  final AppDatabase appDatabase;

  VolunteeringDao({required this.appDatabase});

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
    final rows = await db.query('favorites');
    return rows.map((row) => (row['id'] as num).toInt()).toSet();
  }

  Future<void> addFavorite(int id) async {
    final db = await appDatabase.database;
    await db.insert(
      'favorites',
      {'id': id},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFavorite(int id) async {
    final db = await appDatabase.database;
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }
}
