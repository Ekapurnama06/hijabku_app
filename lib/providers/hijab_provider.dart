import 'package:flutter/material.dart';
import '../models/hijab_model.dart';
import '../services/api_service.dart';
import '../database/database_helper.dart';

class HijabProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbService = DatabaseHelper.instance; // Menggunakan singleton instance

  List<HijabModel> _hijabs = [];         // Data katalog dari API
  List<HijabModel> _myCollections = [];  // Data koleksi dari Database Lokal
  List<String> _categories = [];
  String? _selectedCategory;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  // --- GETTERS ---

  List<HijabModel> get hijabs {
    List<HijabModel> filtered = _hijabs;
    if (_selectedCategory != null) {
      filtered = filtered.where((h) => h.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((h) =>
      h.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          h.description.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    return filtered;
  }

  // GETTER: Fitur READ (Melihat Koleksi Utama)
  List<HijabModel> get myCollections => _myCollections;

  // GETTER: Fitur READ (Melihat Favorit Sesuai Request Anda)
  // Fungsi ini menyaring koleksi lokal yang memiliki nilai isFavorite == 1
  List<HijabModel> get favoriteCollections {
    return _myCollections.where((item) => item.isFavorite == 1).toList();
  }

  List<String> get categories => _categories;
  String? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Statistik untuk Dashboard
  int get totalProducts => _hijabs.length;
  int get myCollectionCount => _myCollections.length;

  // --- FETCH FROM API SERVICE ---

  Future<void> fetchHijabs() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _hijabs = await _apiService.fetchHijabs();
      if (_hijabs.isNotEmpty) {
        _categories = _hijabs.map((e) => e.category).toSet().toList();
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = "Gagal memuat data API: $e";
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- LOCAL DATABASE OPERATIONS (CRUD & FAVORITE) ---

  // Fitur READ: Memuat data koleksi pribadi
  Future<void> loadMyCollection() async {
    try {
      _myCollections = await _dbService.getAllCollections();
      notifyListeners(); // Refresh Dashboard & Koleksi Pribadi
    } catch (e) {
      _errorMessage = 'Error loading collection: $e';
      debugPrint(_errorMessage);
    }
  }

  // Fitur CREATE: Menambah ke koleksi pribadi
  Future<bool> addToCollection(HijabModel hijab) async {
    try {
      await _dbService.insertCollection(hijab);
      await loadMyCollection();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error adding to collection: $e");
      return false;
    }
  }

  // Alias untuk kompatibilitas
  Future<void> addCollection(HijabModel hijab) async {
    await addToCollection(hijab);
  }

  // Fitur UPDATE: Mengedit produk
  Future<void> updateMyCollection(HijabModel hijab) async {
    try {
      await _dbService.updateCollection(hijab);
      await loadMyCollection();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error updating collection: $e';
      debugPrint(_errorMessage);
    }
  }

  // Fitur FAVORITE (Mengubah status favorit di database)
  Future<void> toggleFavorite(HijabModel hijab) async {
    try {
      if (hijab.isFavorite == 1) {
        await _dbService.removeFromFavorites(hijab.id!);
      } else {
        await _dbService.addToFavorites(hijab);
      }
      // WAJIB: Memuat ulang data dari DB agar getter favoriteCollections terupdate
      await loadMyCollection();
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
    }
  }

  // Fitur DELETE
  Future<void> deleteCollection(int id) async {
    try {
      final result = await _dbService.deleteCollection(id);
      if (result > 0) {
        await loadMyCollection();
      }
    } catch (e) {
      _errorMessage = 'Error deleting: $e';
      debugPrint(_errorMessage);
    }
  }

  // --- FILTERS & UTILS ---

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = null;
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> refresh() async {
    await fetchHijabs();
    await loadMyCollection();
  }
}