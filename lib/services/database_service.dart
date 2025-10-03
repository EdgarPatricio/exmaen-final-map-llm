import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/marker_location.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  // Inicializa la base de datos
  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'markers_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          "CREATE TABLE markers(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, latitude REAL, longitude REAL)",
        );
      },
    );
  }

  // Inserta un nuevo marcador
  Future<void> insertMarker(MarkerLocation marker) async {
    final db = await database;
    await db.insert(
      'markers',
      marker.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Recupera todos los marcadores
  Future<List<MarkerLocation>> getMarkers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('markers');

    return List.generate(maps.length, (i) {
      return MarkerLocation.fromMap(maps[i]);
    });
  }
}
