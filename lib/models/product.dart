class Product {
  final int? id;
  final String brand;
  final String name;
  final double price;
  final double oldPrice;
  final int discount;      // percentage
  final double rating;
  final int reviews;
  final String image;      // thumbnail url
  final String category;
  bool isFavorite;

  Product({
    this.id,
    required this.brand,
    required this.name,
    required this.price,
    required this.oldPrice,
    required this.discount,
    required this.rating,
    required this.reviews,
    required this.image,
    this.category = "Mens",
    this.isFavorite = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Current exchange rate simulation: 1 USD = 85 INR
    const double exchangeRate = 85.0;
    
    final double rawPrice = (json['price'] ?? 0).toDouble();
    final double discountPercent = (json['discountPercentage'] ?? 0).toDouble();
    
    // Multipliers to match Amazon/Flipkart ranges (₹500 - ₹80,000)
    double categoryMultiplier = 1.0;
    String apiCat = (json['category'] ?? "").toString().toLowerCase();
    
    if (apiCat.contains("smartphones") || apiCat.contains("laptops")) {
      categoryMultiplier = 2.0; // Higher range for electronics
    } else if (apiCat.contains("clothing") || apiCat.contains("shoes")) {
      categoryMultiplier = 1.5;
    }
    
    final double inrPrice = rawPrice * exchangeRate * categoryMultiplier;
    
    // Calculating realistic old price based on discount
    final double calculatedOldPrice = discountPercent > 0 
        ? inrPrice / (1 - (discountPercent / 100))
        : inrPrice * 1.35;

    return Product(
      id: json['id'],
      brand: json['brand'] ?? "Generic",
      name: json['title'] ?? "",
      price: double.parse(inrPrice.toStringAsFixed(0)), 
      oldPrice: double.parse(calculatedOldPrice.toStringAsFixed(0)),
      discount: discountPercent.round(),
      rating: (json['rating'] ?? 4.2).toDouble(),
      reviews: (json['stock'] ?? 50) * 4,
      image: json['thumbnail'] ?? "",
      category: json['category'] ?? "Mens",
      isFavorite: false,
    );
  }
}
