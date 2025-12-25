import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/theme_provider.dart';
import '../services/shared_pref_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SharedPrefService _prefs = SharedPrefService();
  final ImagePicker _picker = ImagePicker();

  String _userName = '';
  String _userEmail = '';
  String? _profilePath; // Menyimpan path gambar profil

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await _prefs.getUserName();
    final email = await _prefs.getUserEmail();
    final profile = await _prefs.getUserProfile(); // Mengambil path foto dari local storage

    setState(() {
      _userName = name;
      _userEmail = email;
      _profilePath = profile;
    });
  }

  // FUNGSI BARU: Mengambil gambar dari Galeri
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50, // Kompresi agar penyimpanan tidak bengkak
    );

    if (image != null) {
      await _prefs.setUserProfile(image.path); // Simpan path ke SharedPreferences
      setState(() {
        _profilePath = image.path;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil diperbarui')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- PROFILE CARD DENGAN FOTO & EDIT ---
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Avatar dengan tombol kamera
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Theme.of(context).primaryColor,
                        backgroundImage: _profilePath != null
                            ? FileImage(File(_profilePath!))
                            : null,
                        child: _profilePath == null
                            ? const Icon(Icons.person, size: 40, color: Colors.white)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.pink,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // Info Teks (Nama & Email)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName.isEmpty ? "Pengguna HijabKu" : _userName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _userEmail.isEmpty ? "user@hijabku.com" : _userEmail,
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  // Tombol Edit Profil
                  IconButton(
                    icon: const Icon(Icons.edit_note, color: Colors.blueGrey),
                    onPressed: _showEditProfileDialog,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- TAMPILAN (DARK MODE) ---
          const Text('Tampilan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return SwitchListTile(
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Aktifkan tema gelap'),
                  secondary: Icon(themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                  value: themeProvider.isDarkMode,
                  onChanged: (value) => themeProvider.toggleTheme(),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // --- TENTANG APLIKASI & RATING ---
          const Text('Tentang Aplikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Versi Aplikasi'),
                  subtitle: const Text('1.0.0'),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'HijabKu',
                    applicationVersion: '1.0.0',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: const Text('Beri Rating'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showRatingDialog(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- DANGER ZONE (RESET DATA) ---
          Card(
            color: Colors.red[50],
            child: ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Reset Data', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              subtitle: const Text('Hapus semua data lokal'),
              onTap: _showResetDialog,
            ),
          ),
        ],
      ),
    );
  }

  // --- DIALOGS ---

  void _showRatingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nilai Aplikasi Kami'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Seberapa suka Anda dengan aplikasi HijabKu?'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) => const Icon(Icons.star, color: Colors.amber, size: 32)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Nanti')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Terima kasih atas penilaian Anda!')));
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _userEmail);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Alamat Email', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await _prefs.setUserName(nameController.text);
              await _prefs.setUserEmail(emailController.text);
              await _loadUserData(); // Refresh UI
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil disimpan')));
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Data'),
        content: const Text('Ini akan menghapus foto profil, nama, email, dan tema. Lanjutkan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await _prefs.clearAll();
              setState(() {
                _profilePath = null;
                _userName = 'Pengguna HijabKu';
                _userEmail = 'user@hijabku.com';
              });
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua data lokal dihapus')));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus Semua', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}