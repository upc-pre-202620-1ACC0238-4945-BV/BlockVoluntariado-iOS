import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final path = join(await getDatabasesPath(), 'block_voluntariado.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE convocatorias (
            id INTEGER PRIMARY KEY,
            organization_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            causa_type TEXT NOT NULL,
            total_vacancies TEXT NOT NULL,
            occupied_vacancies TEXT NOT NULL,
            start_date TEXT NOT NULL,
            end_date TEXT NOT NULL,
            start_time TEXT NOT NULL,
            end_time TEXT NOT NULL,
            address_line TEXT NOT NULL,
            district TEXT NOT NULL,
            latitude REAL,
            longitude REAL,
            status TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY
          )
        ''');
        await db.execute('''
          CREATE TABLE user_favorites (
            user_id INTEGER NOT NULL,
            convocatoria_id INTEGER NOT NULL,
            PRIMARY KEY (user_id, convocatoria_id)
          )
        ''');
        await db.execute('''
          CREATE TABLE volunteer_profile (
            id INTEGER PRIMARY KEY,
            user_id INTEGER NOT NULL,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            dni_document TEXT NOT NULL,
            university_name TEXT NOT NULL,
            student_code TEXT NOT NULL,
            phone_number TEXT NOT NULL,
            accumulated_hours INTEGER NOT NULL,
            causes_csv TEXT NOT NULL,
            availability TEXT NOT NULL,
            preferred_modality TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE applications (
            id INTEGER PRIMARY KEY,
            convocatoria_id INTEGER NOT NULL,
            convocatoria_title TEXT NOT NULL,
            organization_name TEXT NOT NULL,
            status TEXT NOT NULL,
            motivation TEXT NOT NULL,
            applied_at TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS user_favorites (
              user_id INTEGER NOT NULL,
              convocatoria_id INTEGER NOT NULL,
              PRIMARY KEY (user_id, convocatoria_id)
            )
          ''');
        }
      },
    );
  }
}
