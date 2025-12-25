import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/hijab_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  // Mendukung pemanggilan DatabaseService() seperti factory di kode lama Anda
  factory DatabaseService() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('hijabku.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5, // Mendukung fitur favorites dan skema lengkap
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    // Tabel Koleksi Pribadi (Lengkap dengan kolom isFavorite)
    await db.execute('''
      CREATE TABLE my_collection (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        material TEXT,
        price TEXT,
        description TEXT,
        imageUrl TEXT, 
        category TEXT,
        colors TEXT,
        selectedColor TEXT,
        isFromApi INTEGER,
        quantity INTEGER,
        isFavorite INTEGER DEFAULT 0
      )
    ''');

    // Tabel Favorit (Untuk menyimpan data favorit dari API/Luar koleksi)
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY, 
        name TEXT,
        material TEXT,
        price TEXT, 
        description TEXT,
        imageUrl TEXT,
        category TEXT,
        colors TEXT,
        selectedColor TEXT,
        isFromApi INTEGER,
        quantity INTEGER,
        isFavorite INTEGER DEFAULT 1
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try { await db.execute("ALTER TABLE my_collection ADD COLUMN price TEXT"); } catch (e) {}
      try { await db.execute("ALTER TABLE my_collection ADD COLUMN description TEXT"); } catch (e) {}
    }
    if (oldVersion < 3) {
      try { await db.execute("ALTER TABLE my_collection ADD COLUMN category TEXT"); } catch (e) {}
      try { await db.execute("ALTER TABLE my_collection ADD COLUMN colors TEXT"); } catch (e) {}
      try { await db.execute("ALTER TABLE my_collection ADD COLUMN selectedColor TEXT"); } catch (e) {}
      try { await db.execute("ALTER TABLE my_collection ADD COLUMN isFromApi INTEGER"); } catch (e) {}
      try { await db.execute("ALTER TABLE my_collection RENAME COLUMN image TO imageUrl"); } catch (e) {}
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS favorites (
          id INTEGER PRIMARY KEY, 
          name TEXT,
          material TEXT,
          price TEXT, 
          description TEXT,
          imageUrl TEXT,
          category TEXT,
          colors TEXT,
          selectedColor TEXT,
          isFromApi INTEGER,
          quantity INTEGER,
          isFavorite INTEGER
        )
      ''');
    }
    if (oldVersion < 5) {
      try { await db.execute("ALTER TABLE my_collection ADD COLUMN isFavorite INTEGER DEFAULT 0"); } catch (e) {}
      try { await db.execute("ALTER TABLE my_collection ADD COLUMN quantity INTEGER DEFAULT 1"); } catch (e) {}
    }
  }

  // --- FITUR CRUD KOLEKSI PRIBADI ---

  Future<List<HijabModel>> getAllCollections() async {
    final db = await instance.database;
    final result = await db.query('my_collection', orderBy: 'id DESC');
    return result.map((json) => HijabModel.fromDatabase(json)).toList();
  }

  Future<int> insertCollection(HijabModel hijab) async {
    final db = await instance.database;
    return await db.insert('my_collection', hijab.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateCollection(HijabModel hijab) async {
    final db = await instance.database;
    return await db.update(
      'my_collection',
      hijab.toMap(),
      where: 'id = ?',
      whereArgs: [hijab.id],
    );
  }

  Future<int> deleteFromCollection(int id) async {
    final db = await instance.database;
    return await db.delete('my_collection', where: 'id = ?', whereArgs: [id]);
  }

  // --- FITUR FAVORIT ---

  Future<void> toggleFavoriteInCollection(int id, int currentStatus) async {
    final db = await instance.database;
    int newStatus = currentStatus == 1 ? 0 : 1;
    await db.rawUpdate('UPDATE my_collection SET isFavorite = ? WHERE id = ?', [newStatus, id]);
  }

  Future<List<HijabModel>> getFavoriteHijabs() async {
    final db = await instance.database;
    final result = await db.query('my_collection', where: 'isFavorite = ?', whereArgs: [1]);
    return result.map((json) => HijabModel.fromDatabase(json)).toList();
  }

  // --- LOGIKA TABEL FAVORIT TERPISAH (Untuk Data API) ---

  Future<bool> isFavorite(int id) async {
    final db = await instance.database;
    final maps = await db.query('favorites', where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty;
  }

  Future<int> addToFavorites(HijabModel hijab) async {
    final db = await instance.database;
    return await db.insert(
      'favorites',
      hijab.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> removeFromFavorites(int id) async {
    final db = await instance.database;
    return await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  // --- METODE STATISTIK ---

  // Hitung total produk di katalog (Sesuaikan nama tabel jika Anda punya tabel produk terpisah)
  Future<int> getTotalProducts() async {
    final db = await instance.database;
    // Jika katalog Anda adalah tabel berbeda, ganti 'my_collection' menjadi 'products'
    final res = await db.rawQuery('SELECT COUNT(*) FROM my_collection');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  // Hitung total koleksi pribadi
  Future<int> getTotalCollection() async {
    final db = await instance.database;
    final res = await db.rawQuery('SELECT COUNT(*) FROM my_collection');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  // Hitung total favorit dari koleksi pribadi
  Future<int> getTotalFavorites() async {
    final db = await instance.database;
    final res = await db.rawQuery('SELECT COUNT(*) FROM my_collection WHERE isFavorite = 1');
    return Sqflite.firstIntValue(res) ?? 0;
  }
}