import 'package:flutter/material.dart';
import '../models/hijab_model.dart';
import '../database/database_helper.dart';

class FavoriteProvider with ChangeNotifier {
  final DatabaseHelper _dbService = DatabaseHelper();

  List<HijabModel> _favorites = [];
  bool _isLoading = false;

  // --- GETTERS ---
  List<HijabModel> get favorites => _favorites;
  bool get isLoading => _isLoading;

  // Ini yang akan dipanggil di Dashboard (Statistik)
  int get favoriteCount => _favorites.length;

  FavoriteProvider() {
    loadFavorites();
  }

  // --- METHODS ---

  // Memuat data dari database dan memberi tahu UI untuk update
  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _dbService.getFavorites();
      _favorites = data;
      debugPrint('FavoriteProvider: ${data.length} item favorit dimuat.');
    } catch (e) {
      debugPrint('FavoriteProvider Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cek status untuk menentukan warna ikon hati (Merah/Putih)
  bool isFavorite(int? id) {
    if (id == null) return false;
    return _favorites.any((element) => element.id == id);
  }

  // Fungsi utama untuk tombol favorit dengan Logika Debugging
  Future<void> toggleFavorite(HijabModel hijab) async {
    debugPrint("Mencoba toggle produk ID: ${hijab.id}");

    // Validasi ID agar tidak terjadi error Database
    if (hijab.id == null) {
      debugPrint("ERROR: ID Produk NULL, tidak bisa simpan ke DB");
      return;
    }

    try {
      // Cek apakah produk sudah ada di database
      final isExist = await _dbService.isFavorite(hijab.id!);

      if (isExist) {
        debugPrint("ID ${hijab.id} ditemukan, menghapus dari favorit...");
        await _dbService.removeFromFavorites(hijab.id!);
      } else {
        debugPrint("ID ${hijab.id} tidak ditemukan, menambah ke favorit...");
        await _dbService.addToFavorites(hijab);
      }

      // Sinkronisasi ulang data memori dengan data Database
      await loadFavorites();

      // Memberi laporan jumlah terbaru ke terminal
      debugPrint("Jumlah favorit sekarang: ${_favorites.length}");

    } catch (e) {
      debugPrint("Gagal total (FavoriteProvider Toggle Error): $e");
    }
  }

  // Fungsi khusus jika ingin menghapus langsung berdasarkan ID (misal dari halaman favorit)
  Future<void> removeFromFavorites(int id) async {
    try {
      await _dbService.removeFromFavorites(id);
      await loadFavorites();
    } catch (e) {
      debugPrint('Error removing favorite: $e');
    }
  }
}