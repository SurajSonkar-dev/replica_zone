import 'product.dart';

class OrderItem {
  final String id;
  final Product product;
  final DateTime date;
  final String status; // Pending, Shipped, Delivered

  OrderItem({
    required this.id,
    required this.product,
    required this.date,
    this.status = "Pending",
  });
}
