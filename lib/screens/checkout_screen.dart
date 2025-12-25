import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart'; // Import Provider Riwayat

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Ringkasan Pesanan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Divider(),
                ...cart.items.map((item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.name),
                  subtitle: Text('Warna: ${item.selectedColor ?? "Default"}'),
                  trailing: Text('Rp ${item.price.toInt()}'),
                )),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Total Tagihan',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(
                    'Rp ${cart.totalPrice.toInt()}',
                    style: const TextStyle(
                        color: Colors.pink,
                        fontWeight: FontWeight.bold,
                        fontSize: 18
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Metode Pembayaran',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.account_balance_wallet, color: Colors.blue),
                    title: Text('Transfer Bank (Otomatis)'),
                    trailing: Icon(Icons.check_circle, color: Colors.green),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _showSuccessDialog(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('BAYAR SEKARANG',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 16),
            const Text('Pembayaran Berhasil!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Terima kasih telah berbelanja di HijabKu'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final cart = context.read<CartProvider>();

                // 1. Tambahkan ke riwayat pesanan sebelum keranjang dikosongkan
                context.read<OrderProvider>().addOrder(
                    cart.items,
                    cart.totalPrice
                );

                // 2. Kosongkan keranjang
                cart.clearCart();

                // 3. Kembali ke halaman utama (Home)
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Kembali ke Katalog'),
            ),
          ],
        ),
      ),
    );
  }
}