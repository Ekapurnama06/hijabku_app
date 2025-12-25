import 'hijab_model.dart';

class OrderModel {
  final String id;
  final DateTime date;
  final double totalAmount;
  final List<HijabModel> items;

  OrderModel({
    required this.id,
    required this.date,
    required this.totalAmount,
    required this.items,
  });
}