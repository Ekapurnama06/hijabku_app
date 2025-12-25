import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/hijab_model.dart';
import '../providers/favorite_provider.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

class DetailScreen extends StatefulWidget {
  final HijabModel hijab;

  const DetailScreen({super.key, required this.hijab});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  String selectedColor = "Dusty Pink";
  final List<String> availableColors = [
    "Dusty Pink", "Cream", "Black", "Putih", "Coklat",
    "Navy", "Maroon", "Grey", "Mocca", "Sage"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'hijab-${widget.hijab.id}',
                child: CachedNetworkImage(
                  imageUrl: widget.hijab.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.error, size: 80),
                  ),
                ),
              ),
            ),
            actions: [
              // --- INTEGRASI FAVORITE DISINI ---
              Consumer<FavoriteProvider>(
                builder: (context, favProvider, child) {
                  // Cek apakah produk ini ada dalam daftar favorit
                  final bool isFav = favProvider.isFavorite(widget.hijab.id);

                  return IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.white,
                    ),
                    onPressed: () async {
                      // 1. Jalankan fungsi toggle di provider (Database + NotifyListeners)
                      await favProvider.toggleFavorite(widget.hijab);

                      if (!mounted) return;

                      // 2. Feedback visual menggunakan Snackbar
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isFav ? 'Dihapus dari favorit' : 'Ditambahkan ke favorit',
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: isFav ? Colors.black87 : Colors.pink,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.hijab.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rp ${widget.hijab.price.toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        label: Text(widget.hijab.category),
                        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      ),
                      Chip(
                        label: Text(widget.hijab.material),
                        backgroundColor: Colors.purple.withOpacity(0.1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.hijab.description,
                    style: TextStyle(fontSize: 15, color: Colors.grey[700], height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // PILIH WARNA
                  const Text(
                    "Pilih Warna",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: availableColors.map((color) {
                      bool isSelected = selectedColor == color;
                      return ChoiceChip(
                        label: Text(color),
                        selected: isSelected,
                        selectedColor: Colors.pink.shade100,
                        onSelected: (bool selected) {
                          setState(() { selectedColor = color; });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Spesifikasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          _buildSpecRow('Material', widget.hijab.material),
                          _buildSpecRow('Kategori', widget.hijab.category),
                          _buildSpecRow('Sumber', widget.hijab.isFromApi ? 'API' : 'Koleksi Pribadi'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomButton(context),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () {
              final hijabToCart = widget.hijab.copyWith(selectedColor: selectedColor);
              context.read<CartProvider>().addToCart(hijabToCart);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${widget.hijab.name} ($selectedColor) ditambah!'),
                  backgroundColor: Colors.green,
                  action: SnackBarAction(
                    label: 'LIHAT',
                    textColor: Colors.white,
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen())),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.shopping_cart),
            label: const Text('Tambah ke Keranjang'),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}