import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/hijab_model.dart';
import '../providers/hijab_provider.dart';

class KoleksiPribadiScreen extends StatefulWidget {
  const KoleksiPribadiScreen({super.key});

  @override
  State<KoleksiPribadiScreen> createState() => _KoleksiPribadiScreenState();
}

class _KoleksiPribadiScreenState extends State<KoleksiPribadiScreen> {
  // --- FITUR UPDATE & CREATE (FORM MODAL) ---
  void _showForm(HijabModel? hijab) {
    final nameController = TextEditingController(text: hijab?.name ?? '');
    final descController = TextEditingController(text: hijab?.description ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hijab == null ? 'Tambah Koleksi' : 'Edit Koleksi',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Hijab',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  final provider =
                  Provider.of<HijabProvider>(context, listen: false);

                  if (hijab == null) {
                    // ACTION: CREATE
                    await provider.addCollection(HijabModel(
                      name: nameController.text,
                      description: descController.text,
                      price: 0,
                      imageUrl: '',
                      category: 'Koleksi Pribadi',
                    ));
                  } else {
                    // ACTION: UPDATE (Mengedit produk yang sudah ada)
                    await provider.updateMyCollection(hijab.copyWith(
                      name: nameController.text,
                      description: descController.text,
                    ));
                  }

                  if (mounted) Navigator.pop(context);
                },
                child: Text(
                  hijab == null ? 'Simpan Koleksi' : 'Update Perubahan',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Koleksi Pribadi'),
        elevation: 0,
      ),
      // --- FITUR READ (Menampilkan data otomatis via Consumer) ---
      body: Consumer<HijabProvider>(
        builder: (context, provider, child) {
          if (provider.myCollections.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 10),
                  const Text('Belum ada koleksi pribadi',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: provider.myCollections.length,
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemBuilder: (context, index) {
              final item = provider.myCollections[index];

              // IMPLEMENTASI KODE YANG ANDA BERIKAN
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 2,
                child: ListTile(
                  // Fitur UPDATE: Memicu form edit saat kartu diklik
                  onTap: () => _showForm(item),
                  leading: const CircleAvatar(
                    backgroundColor: Colors.pink,
                    child: Icon(Icons.image, color: Colors.white),
                  ),
                  title: Text(item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(item.description,
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol Favorit
                      IconButton(
                        icon: Icon(
                          item.isFavorite == 1
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.red,
                        ),
                        onPressed: () => provider.toggleFavorite(item),
                      ),
                      // Tombol Delete
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.grey),
                        onPressed: () => provider.deleteCollection(item.id!),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}