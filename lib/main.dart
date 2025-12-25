import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/hijab_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/themes.dart';

void main() async {
  // Memastikan binding Flutter siap sebelum menjalankan inisialisasi async
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // Membungkus seluruh aplikasi dengan MultiProvider agar semua Provider aktif
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => HijabProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()), // FavoriteProvider sudah terdaftar di sini
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Karena MultiProvider sudah ada di main(), di sini kita tinggal gunakan Consumer
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'HijabKu - Katalog Hijab',
          debugShowCheckedModeBanner: false,
          theme: AppThemes.lightTheme,
          darkTheme: AppThemes.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}