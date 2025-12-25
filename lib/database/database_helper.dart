import 'package:flutter/material.dart'; // Solusi error debugPrint
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/hijab_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static DatabaseHelper get instance => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'hijabku_database.db');
    return await openDatabase(
      path,
      version: 5, // Dinaikkan ke versi 5 untuk memicu upgrade schema
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    // Tabel Koleksi Pribadi
    await db.execute('''
      CREATE TABLE my_collection (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT, 
        material TEXT, 
        price TEXT, 
        description TEXT, 
        imageUrl TEXT, 
        category TEXT
      )
    ''');

    // Tabel Favorit (Sudah diperbaiki dengan kolom yang lengkap)
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY, 
        name TEXT, 
        material TEXT, 
        price REAL, 
        description TEXT, 
        imageUrl TEXT, 
        category TEXT,
        isFromApi INTEGER,  -- Kolom yang sebelumnya menyebabkan error
        quantity INTEGER,
        isFavorite INTEGER
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Jika versi lama kurang dari 5, hapus tabel lama dan buat baru
    if (oldVersion < 5) {
      await db.execute('DROP TABLE IF EXISTS favorites');
      await db.execute('DROP TABLE IF EXISTS my_collection');
      await _onCreate(db, newVersion);
    }
  }

  // --- FUNGSI KOLEKSI PRIBADI (CRUD) ---

  Future<List<HijabModel>> getAllCollections() async {
    final db = await database;
    final result = await db.query('my_collection', orderBy: 'id DESC');
    return result.map((json) => HijabModel.fromDatabase(json)).toList();
  }

  Future<int> insertCollection(HijabModel hijab) async {
    final db = await database;
    return await db.insert(
      'my_collection',
      {
        'name': hijab.name,
        'material': hijab.category,
        'price': hijab.price.toString(),
        'description': hijab.description,
        'imageUrl': hijab.imageUrl,
        'category': 'Pribadi',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateCollection(HijabModel hijab) async {
    final db = await database;
    return await db.update(
      'my_collection',
      {
        'name': hijab.name,
        'material': hijab.category,
        'price': hijab.price.toString(),
        'description': hijab.description,
        'imageUrl': hijab.imageUrl,
        'category': 'Pribadi',
      },
      where: 'id = ?',
      whereArgs: [hijab.id],
    );
  }

  Future<int> deleteCollection(int id) async {
    final db = await database;
    return await db.delete(
      'my_collection',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- FUNGSI FAVORIT ---

  Future<List<HijabModel>> getFavorites() async {
    final db = await database;
    final result = await db.query('favorites');
    return result.map((json) => HijabModel.fromDatabase(json)).toList();
  }

  Future<bool> isFavorite(int id) async {
    final db = await database;
    final maps = await db.query('favorites', where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty;
  }

  Future<int> addToFavorites(HijabModel hijab) async {
    try {
      final db = await database;
      // Menggunakan toJson() karena skema tabel sekarang sudah cocok
      return await db.insert(
        'favorites',
        hijab.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint("Database Error (addToFavorites): $e");
      return -1;
    }
  }

  Future<int> removeFromFavorites(int id) async {
    final db = await database;
    return await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  // --- FUNGSI STATISTIK ---

  Future<int> getTotalFavorites() async {
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) FROM favorites');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getTotalCollection() async {
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) FROM my_collection');
    return Sqflite.firstIntValue(res) ?? 0;
  }
}