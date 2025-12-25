import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/hijab_model.dart';

class OrderProvider with ChangeNotifier {
  final List<OrderModel> _orders = [];

  List<OrderModel> get orders => [..._orders];

  void addOrder(List<HijabModel> cartItems, double total) {
    _orders.insert(
      0,
      OrderModel(
        id: DateTime.now().toString(),
        date: DateTime.now(),
        totalAmount: total,
        items: cartItems,
      ),
    );
    notifyListeners();
  }
}