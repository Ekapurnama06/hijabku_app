import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/hijab_model.dart';
import '../providers/hijab_provider.dart';

class AddEditScreen extends StatefulWidget {
  final HijabModel? hijab; // Menambahkan parameter hijab untuk mode edit

  const AddEditScreen({super.key, this.hijab});

  // --- FUNGSI NAVIGASI STATIC ---
  // Kode Navigator.push dimasukkan ke sini untuk memudahkan pemanggilan
  static void open(BuildContext context, {HijabModel? hijab}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditScreen(hijab: hijab),
      ),
    );
  }

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  String _selectedMaterial = 'Rayon';

  @override
  void initState() {
    super.initState();
    // Jika ada data hijab (Mode Edit), isi controller dengan data lama
    if (widget.hijab != null) {
      _namaController.text = widget.hijab!.name;
      _hargaController.text = widget.hijab!.price.toString();
      _deskripsiController.text = widget.hijab!.description;
      // Pastikan material lama ada dalam list dropdown, jika tidak gunakan default
      if (['Rayon', 'Satin', 'Ceruty', 'Voal'].contains(widget.hijab!.category)) {
        _selectedMaterial = widget.hijab!.category;
      }
    }
  }

  void _simpanData() async {
    if (_namaController.text.isEmpty || _hargaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan Harga tidak boleh kosong!')),
      );
      return;
    }

    final provider = Provider.of<HijabProvider>(context, listen: false);
    bool success = false;

    if (widget.hijab == null) {
      // --- MODE TAMBAH (CREATE) ---
      final newHijab = HijabModel(
        name: _namaController.text,
        category: _selectedMaterial,
        price: double.tryParse(_hargaController.text) ?? 0.0,
        description: _deskripsiController.text,
        imageUrl: 'assets/images/default.jpg',
      );
      // Memanggil method addToCollection yang sudah kita perbaiki di Provider
      success = await provider.addToCollection(newHijab);
    } else {
      // --- MODE EDIT (UPDATE) ---
      // Gunakan copyWith agar ID dan status favorit tetap terjaga
      final updatedHijab = widget.hijab!.copyWith(
        name: _namaController.text,
        category: _selectedMaterial,
        price: double.tryParse(_hargaController.text) ?? 0.0,
        description: _deskripsiController.text,
      );

      // Memanggil method update di provider
      await provider.updateMyCollection(updatedHijab);
      success = true;
    }

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(widget.hijab == null ? 'Berhasil Disimpan!' : 'Berhasil Diperbarui!'),
            backgroundColor: Colors.green
        ),
      );
      Navigator.pop(context);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memproses data.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Judul AppBar dinamis berdasarkan mode
    final isEdit = widget.hijab != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Koleksi" : "Tambah Koleksi",
            style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: "Nama Hijab",
                prefixIcon: Icon(Icons.label_important),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedMaterial,
              decoration: const InputDecoration(
                labelText: "Material Hijab",
                prefixIcon: Icon(Icons.layers),
                border: OutlineInputBorder(),
              ),
              items: ['Rayon', 'Satin', 'Ceruty', 'Voal']
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedMaterial = val!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hargaController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Harga (Rp)",
                prefixIcon: Container(
                  width: 40,
                  alignment: Alignment.center,
                  child: const Text("Rp", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _deskripsiController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Deskripsi Singkat",
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _simpanData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(isEdit ? "Update Perubahan" : "Simpan Koleksi",
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}