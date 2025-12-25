import 'package:flutter/material.dart';
import '../models/hijab_model.dart';

class CartProvider with ChangeNotifier {
  // Menggunakan nama variabel _items agar konsisten dengan getter di bawah
  final List<HijabModel> _items = [];

  // Mendapatkan daftar barang di keranjang
  List<HijabModel> get items => _items;

  // Mendapatkan jumlah barang di keranjang
  int get itemCount => _items.length;

  // --- LOGIKA UPDATE QUANTITY BARU ---
  void updateQuantity(int index, int newQuantity) {
    if (newQuantity < 1) return; // Jangan biarkan jumlah kurang dari 1

    if (index >= 0 && index < _items.length) {
      // Menggunakan copyWith untuk memperbarui quantity pada index tertentu
      _items[index] = _items[index].copyWith(quantity: newQuantity);
      notifyListeners(); // Memberi tahu UI untuk update total harga & tampilan
    }
  }

  // Menambah produk ke keranjang
  void addToCart(HijabModel hijab) {
    _items.add(hijab);
    notifyListeners();
  }

  // Menghapus satu item spesifik berdasarkan Index
  void removeItem(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  // Menghapus barang tertentu berdasarkan Objek Hijab
  void removeFromCart(HijabModel hijab) {
    _items.remove(hijab);
    notifyListeners();
  }

  // --- LOGIKA TOTAL HARGA BARU ---
  // Menghitung total harga otomatis berdasarkan harga dikalikan quantity tiap item
  double get totalPrice {
    return _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  // Menghapus semua isi keranjang
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}