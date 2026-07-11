class CartItem {
  final String brand;
  final String name;
  final String color;
  final String size;
  final double price;
  final double oldPrice;
  final int discount;
  final String image;
  int qty;
  bool selected;

  CartItem({
    required this.brand,
    required this.name,
    required this.color,
    required this.size,
    required this.price,
    required this.oldPrice,
    required this.discount,
    required this.image,
    this.qty = 1,
    this.selected = false,
  });
}