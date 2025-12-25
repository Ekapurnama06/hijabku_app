import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/hijab_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/hijab_model.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<HijabProvider>(context, listen: false);
      if (provider.hijabs.isEmpty) {
        provider.fetchHijabs();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Hijab'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari hijab...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    Provider.of<HijabProvider>(context, listen: false)
                        .setSearchQuery('');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onChanged: (value) {
                Provider.of<HijabProvider>(context, listen: false)
                    .setSearchQuery(value);
              },
            ),
          ),

          // Category Chips
          Consumer<HijabProvider>(
            builder: (context, provider, child) {
              if (provider.categories.isEmpty) return const SizedBox.shrink();

              return SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: provider.categories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('Semua'),
                          selected: provider.selectedCategory == null,
                          onSelected: (_) {
                            provider.setSelectedCategory(null);
                          },
                        ),
                      );
                    }

                    final category = provider.categories[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category),
                        selected: provider.selectedCategory == category,
                        onSelected: (_) {
                          provider.setSelectedCategory(
                              provider.selectedCategory == category
                                  ? null
                                  : category);
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),

          Expanded(
            child: Consumer<HijabProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Memuat produk...'),
                      ],
                    ),
                  );
                }

                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 60, color: Colors.red),
                        const SizedBox(height: 16),
                        Text("Terjadi Kesalahan: ${provider.errorMessage}"),
                        ElevatedButton(
                          onPressed: () => provider.fetchHijabs(),
                          child: const Text('Coba Lagi'),
                        )
                      ],
                    ),
                  );
                }

                if (provider.hijabs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text("Data Kosong"),
                        TextButton(
                          onPressed: () => provider.clearFilters(),
                          child: const Text('Reset Filter'),
                        )
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.fetchHijabs(),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: provider.hijabs.length,
                    itemBuilder: (context, index) {
                      return _buildHijabCard(provider.hijabs[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHijabCard(HijabModel hijab) {
    return Consumer<FavoriteProvider>(
      builder: (context, favoriteProvider, child) {
        return Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(hijab: hijab)),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 7,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'hijab-${hijab.id}',
                        child: CachedNetworkImage(
                          imageUrl: hijab.imageUrl,
                          fit: BoxFit.cover,
                          memCacheHeight: 300,
                          memCacheWidth: 300,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                                child: CircularProgressIndicator(strokeWidth: 2)),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.image_not_supported, size: 50),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 5,
                        right: 5,
                        child: Consumer<FavoriteProvider>(
                          builder: (context, favProvider, child) {
                            // PERBAIKAN: Gunakan fungsi sinkronis untuk menghindari error tipe data
                            final isFav = favProvider.isFavorite(hijab.id!);

                            return CircleAvatar(
                              // PERBAIKAN: Menggunakan .withValues sesuai standar Flutter terbaru
                              backgroundColor: Colors.white.withValues(alpha: 0.8),
                              radius: 16,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  isFav ? Icons.favorite : Icons.favorite_border,
                                  color: isFav ? Colors.red : Colors.grey,
                                  size: 18,
                                ),
                                onPressed: () => favProvider.toggleFavorite(hijab),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          hijab.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        Text(
                          hijab.category,
                          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                        ),
                        Text(
                          'Rp ${hijab.price.toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
                          style: const TextStyle(
                            color: Color(0xFFE91E63),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Kategori'),
          content: Consumer<HijabProvider>(
            builder: (context, provider, child) {
              return Wrap(
                spacing: 8,
                children: provider.categories.map((category) {
                  return FilterChip(
                    label: Text(category),
                    selected: provider.selectedCategory == category,
                    onSelected: (_) {
                      provider.setSelectedCategory(
                          provider.selectedCategory == category ? null : category);
                    },
                  );
                }).toList(),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Provider.of<HijabProvider>(context, listen: false).clearFilters();
                Navigator.pop(context);
              },
              child: const Text('Reset'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}