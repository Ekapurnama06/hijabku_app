import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hijab_provider.dart';
import '../providers/favorite_provider.dart';
import '../widgets/hijab_logo.dart';
import '../widgets/app_drawer.dart';
import 'catalog_screen.dart';
import 'favorite_screen.dart';
import 'settings_screen.dart';
import 'koleksi_pribadi_screen.dart';

class MenuItemData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  MenuItemData(this.title, this.subtitle, this.icon, this.color, this.onTap);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final hijabProvider = Provider.of<HijabProvider>(context, listen: false);
      final favProvider = Provider.of<FavoriteProvider>(context, listen: false);

      await hijabProvider.fetchHijabs();
      await hijabProvider.loadMyCollection();
      await favProvider.loadFavorites();

      if (mounted) {
        setState(() => _isLoading = false);
        _animController.forward();
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('HijabKu', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Katalog Hijab Modern', style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))
                  .then((_) => _loadData());
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeCard(),
                const SizedBox(height: 24),
                const Text('Statistik', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildStatisticsCards(),
                const SizedBox(height: 24),
                const Text('Menu Utama', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildMenuGrid(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return FadeTransition(
      opacity: _animController,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFE91E63), Color(0xFF9C27B0)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.pink.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
              child: const HijabLogo(size: 40, color: Colors.white),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selamat Datang! 👋', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Temukan koleksi hijab favoritmu', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCards() {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
          .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut)),
      child: Row(
        children: [
          Expanded(
            child: Consumer<HijabProvider>(
              builder: (context, provider, child) => _buildStatCard(
                  'Produk', provider.totalProducts.toString(), Icons.inventory_2_outlined, const Color(0xFF4CAF50)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer<HijabProvider>(
              builder: (context, provider, child) => _buildStatCard(
                  'Koleksi', provider.myCollectionCount.toString(), Icons.bookmark_outline, const Color(0xFF2196F3)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer<FavoriteProvider>(
              builder: (context, favProvider, child) => _buildStatCard(
                  'Favorit', favProvider.favoriteCount.toString(), Icons.favorite_border, const Color(0xFFE91E63)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildMenuGrid() {
    final menuItems = [
      MenuItemData(
        'Katalog Hijab',
        'Lihat semua produk',
        Icons.grid_view_rounded,
        const Color(0xFFE91E63),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogScreen())).then((_) => _loadData()),
      ),
      // INTEGRASI MENU FAVORIT SAYA
      MenuItemData(
        'Favorit Saya',
        'Hijab yang kamu suka',
        Icons.favorite,
        Colors.pinkAccent,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoriteScreen())).then((_) => _loadData()),
      ),
      MenuItemData(
        'Koleksi Pribadi',
        'Tambah hijab sendiri',
        Icons.add_circle_outline,
        const Color(0xFF9C27B0),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KoleksiPribadiScreen())).then((_) => _loadData()),
      ),
      MenuItemData(
        'Pengaturan',
        'Tema & preferensi',
        Icons.settings,
        const Color(0xFF673AB7),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())).then((_) => _loadData()),
      ),
    ];

    return ScaleTransition(
      scale: CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.15,
        ),
        itemCount: menuItems.length,
        itemBuilder: (context, index) => _buildMenuItem(menuItems[index]),
      ),
    );
  }

  Widget _buildMenuItem(MenuItemData item) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: item.color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                child: Icon(item.icon, color: item.color, size: 26),
              ),
              const SizedBox(height: 8),
              Text(item.title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 2),
              Text(item.subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
            ],
          ),
        ),
      ),
    );
  }
}