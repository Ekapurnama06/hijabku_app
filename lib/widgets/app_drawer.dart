import 'dart:io'; // Diperlukan untuk menampilkan file gambar dari memori lokal
import 'package:flutter/material.dart';
import '../screens/cart_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/order_history_screen.dart';
import '../services/shared_pref_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final SharedPrefService prefs = SharedPrefService();

    return Drawer(
      child: Column(
        children: [
          // Header Drawer Dinamis
          FutureBuilder(
            // Mengambil data Nama, Email, dan Path Foto secara bersamaan
            future: Future.wait([
              prefs.getUserName(),
              prefs.getUserEmail(),
              prefs.getUserImage(),
            ]),
            builder: (context, AsyncSnapshot<List<String>> snapshot) {
              // Jika data belum siap, berikan nilai default
              String userName = snapshot.data?[0] ?? 'Pengguna HijabKu';
              String userEmail = snapshot.data?[1] ?? 'user@hijabku.com';
              String imagePath = snapshot.data?[2] ?? '';

              return UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  color: Colors.pink,
                ),
                accountName: Text(
                  userName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                accountEmail: Text(userEmail),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  // Logika menampilkan foto: jika path ada gunakan FileImage, jika tidak kosongkan
                  backgroundImage: imagePath.isNotEmpty
                      ? FileImage(File(imagePath))
                      : null,
                  // Jika foto kosong, tampilkan icon person sebagai placeholder
                  child: imagePath.isEmpty
                      ? const Icon(
                    Icons.person,
                    size: 45,
                    color: Colors.pink,
                  )
                      : null,
                ),
              );
            },
          ),

          // Menu Navigasi
          ListTile(
            leading: const Icon(Icons.home_outlined, color: Colors.pink),
            title: const Text('Katalog Hijab'),
            onTap: () {
              Navigator.pop(context); // Tutup drawer
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined, color: Colors.pink),
            title: const Text('Keranjang Belanja'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: Colors.pink),
            title: const Text('Riwayat Pesanan'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
              );
            },
          ),
          const Divider(), // Garis pembatas
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: Colors.grey),
            title: const Text('Pengaturan'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          const Spacer(), // Mendorong menu ke bawah jika diperlukan
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'v1.0.0',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}