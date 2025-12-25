import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/order_provider.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderData = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: orderData.orders.isEmpty
          ? const Center(child: Text('Belum ada riwayat pesanan.'))
          : ListView.builder(
        itemCount: orderData.orders.length,
        itemBuilder: (ctx, i) {
          final order = orderData.orders[i];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ExpansionTile(
              title: Text(
                'Total: Rp ${order.totalAmount.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.pink),
              ),
              subtitle: Text(
                DateFormat('dd/MM/yyyy HH:mm').format(order.date),
              ),
              children: order.items.map((prod) => ListTile(
                title: Text(prod.name),
                subtitle: Text('Warna: ${prod.selectedColor ?? "Default"}'),
                trailing: Text('Rp ${prod.price.toInt()}'),
              )).toList(),
            ),
          );
        },
      ),
    );
  }
}