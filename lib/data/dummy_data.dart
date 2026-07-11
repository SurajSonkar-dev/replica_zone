import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/address.dart';
import '../models/bank_account.dart';

// Global State Managers
final ValueNotifier<int> notificationCount = ValueNotifier<int>(0);
final List<OrderItem> ordersList = [];
final List<Address> savedAddresses = [];
final List<BankAccount> linkedBanks = [];

// Categories
final List<Map<String, dynamic>> categories = [
  {
    'title': 'Womens',
    'image': 'https://cdn-icons-png.flaticon.com/512/3667/3667231.png',
    'subcategories': ['T-Shirts', 'Dresses', 'Jeans', 'Shoes', 'Bags']
  },
  {
    'title': 'Mens',
    'image': 'https://cdn-icons-png.flaticon.com/512/3667/3667237.png',
    'subcategories': ['Shirts', 'Pants', 'Jackets', 'Shorts', 'Watches']
  },
  {
    'title': 'Kids',
    'image': 'https://cdn-icons-png.flaticon.com/512/3667/3667241.png',
    'subcategories': ['Baby', 'Toddler', 'Boys', 'Girls']
  },
  {
    'title': 'Wetsuits',
    'image': 'https://cdn-icons-png.flaticon.com/512/2972/2972051.png',
    'subcategories': ['Fullsuits', 'Springsuits', 'Tops', 'Boots']
  },
  {
    'title': 'Boards',
    'image': 'https://cdn-icons-png.flaticon.com/512/2972/2972061.png',
    'subcategories': ['Shortboards', 'Longboards', 'Fish', 'Softboards']
  },
  {
    'title': 'Pants',
    'image': 'https://cdn-icons-png.flaticon.com/512/2503/2503380.png',
    'subcategories': ['Jeans', 'Chinos', 'Joggers', 'Cargo']
  },
  {
    'title': 'Jackets',
    'image': 'https://cdn-icons-png.flaticon.com/512/2503/2503383.png',
    'subcategories': ['Hoodies', 'Windbreakers', 'Puffer', 'Denim']
  },
];

// Home screen products
final List<Product> fashionProducts = [
  Product(
    brand: 'Rip Curl',
    name: 'Fun Times Shirt',
    price: 39.99,
    oldPrice: 79.99,
    discount: 50,
    rating: 4.9,
    reviews: 126,
    image: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400',
    category: 'Mens',
    isFavorite: false,
  ),
  Product(
    brand: 'Hurley',
    name: 'Pipeline Short Sleeve',
    price: 47.99,
    oldPrice: 79.99,
    discount: 32,
    rating: 4.8,
    reviews: 94,
    image: 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=400',
    category: 'Mens',
    isFavorite: true,
  ),
  Product(
    brand: 'Rip Curl',
    name: 'Paradise Found',
    price: 59.99,
    oldPrice: 59.99,
    discount: 0,
    rating: 4.7,
    reviews: 45,
    image: 'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?w=400',
    category: 'Womens',
    isFavorite: false,
  ),
  Product(
    brand: 'Billabong',
    name: 'Coastline Shirt',
    price: 34.99,
    oldPrice: 69.99,
    discount: 50,
    rating: 4.5,
    reviews: 78,
    image: 'https://images.unsplash.com/photo-1588731234159-8b99631b3fde?w=400',
    category: 'Womens',
    isFavorite: false,
  ),
];

// Cart items
final List<CartItem> cartItems = [];
final ValueNotifier<List<CartItem>> cartItemsNotifier =
    ValueNotifier<List<CartItem>>([]);

// Wishlist products
final List<Product> wishlist = [];
final ValueNotifier<List<Product>> wishlistNotifier =
    ValueNotifier<List<Product>>([]);

void notifyCartChanged() {
  cartItemsNotifier.value = List<CartItem>.from(cartItems);
}

void notifyWishlistChanged() {
  wishlistNotifier.value = List<Product>.from(wishlist);
}

void toggleWishlist(Product product) {
  final existing = wishlist.any((item) => item.name == product.name);
  if (existing) {
    wishlist.removeWhere((item) => item.name == product.name);
    product.isFavorite = false;
  } else {
    product.isFavorite = true;
    if (!wishlist.any((item) => item.name == product.name)) {
      wishlist.add(product);
    }
  }
  notifyWishlistChanged();
}

void removeProductFromCart(CartItem item) {
  cartItems.remove(item);
  notifyCartChanged();
}

void clearCart() {
  cartItems.clear();
  notifyCartChanged();
}

void addOrder(Product p) {
  ordersList.add(OrderItem(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    product: p,
    date: DateTime.now(),
    status: "Confirmed",
  ));
  notificationCount.value = 1;
}

void addProductToCart(
  Product product, {
  required String size,
  required String color,
}) {
  final existingIndex = cartItems.indexWhere(
    (item) => item.name == product.name,
  );
  if (existingIndex != -1) {
    cartItems[existingIndex].qty += 1;
  } else {
    cartItems.add(
      CartItem(
        brand: product.brand,
        name: product.name,
        color: color,
        size: size,
        price: product.price,
        oldPrice: product.oldPrice,
        discount: product.discount,
        image: product.image,
        selected: true,
      ),
    );
  }
  notifyCartChanged();
}
