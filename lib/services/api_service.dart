import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com';

  static final List<Product> _instantCatalog = [
    Product(
      brand: 'Nike',
      name: 'Laptop Sleeve',
      price: 1599,
      oldPrice: 2199,
      discount: 27,
      rating: 4.6,
      reviews: 1420,
      image:
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400',
      category: 'Electronics',
    ),
    Product(
      brand: 'Dell',
      name: 'Inspiron Laptop',
      price: 54999,
      oldPrice: 64999,
      discount: 15,
      rating: 4.8,
      reviews: 2480,
      image:
          'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=400',
      category: 'Electronics',
    ),
    Product(
      brand: 'HP',
      name: 'Pavilion Gaming Laptop',
      price: 69999,
      oldPrice: 82999,
      discount: 16,
      rating: 4.7,
      reviews: 1820,
      image:
          'https://images.unsplash.com/photo-1593642632823-8f785ba67e45?w=400',
      category: 'Electronics',
    ),
    Product(
      brand: 'Logitech',
      name: 'Wireless Keyboard',
      price: 2499,
      oldPrice: 3299,
      discount: 24,
      rating: 4.7,
      reviews: 1640,
      image:
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400',
      category: 'Electronics',
    ),
    Product(
      brand: 'Lenovo',
      name: 'ThinkPad Keyboard Cover',
      price: 1199,
      oldPrice: 1599,
      discount: 25,
      rating: 4.4,
      reviews: 980,
      image:
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400',
      category: 'Electronics',
    ),
    Product(
      brand: 'Levi\'s',
      name: 'Classic Denim Shirt',
      price: 2499,
      oldPrice: 3499,
      discount: 29,
      rating: 4.6,
      reviews: 1840,
      image:
          'https://images.unsplash.com/photo-1512436991641-6745cdb1723f?w=400',
      category: 'Mens',
    ),
    Product(
      brand: 'Zara',
      name: 'Floral Summer Dress',
      price: 3299,
      oldPrice: 4999,
      discount: 34,
      rating: 4.7,
      reviews: 1520,
      image:
          'https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=400',
      category: 'Womens',
    ),
    Product(
      brand: 'Sabyasachi',
      name: 'Elegant Saree',
      price: 12999,
      oldPrice: 16999,
      discount: 24,
      rating: 4.9,
      reviews: 3280,
      image:
          'https://images.unsplash.com/photo-1617038260897-41a1f14a8ca0?w=400',
      category: 'Womens',
    ),
    Product(
      brand: 'Adidas',
      name: 'Performance Sports Jacket',
      price: 4599,
      oldPrice: 5999,
      discount: 23,
      rating: 4.5,
      reviews: 1210,
      image:
          'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=400',
      category: 'Jackets',
    ),
    Product(
      brand: 'Puma',
      name: 'Sporty Cotton T-Shirt',
      price: 1599,
      oldPrice: 2299,
      discount: 30,
      rating: 4.4,
      reviews: 980,
      image:
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
      category: 'Mens',
    ),
    Product(
      brand: 'Apple',
      name: 'Wireless Earbuds Pro',
      price: 12999,
      oldPrice: 15999,
      discount: 19,
      rating: 4.9,
      reviews: 3620,
      image:
          'https://images.unsplash.com/photo-1606220588913-b3aacb4d2f46?w=400',
      category: 'Electronics',
    ),
    Product(
      brand: 'Samsung',
      name: 'Galaxy Smart Watch',
      price: 10999,
      oldPrice: 13999,
      discount: 21,
      rating: 4.8,
      reviews: 2880,
      image: 'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=400',
      category: 'Electronics',
    ),
    Product(
      brand: 'H&M',
      name: 'Casual Knit Sweater',
      price: 1999,
      oldPrice: 2999,
      discount: 33,
      rating: 4.3,
      reviews: 770,
      image:
          'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=400',
      category: 'Womens',
    ),
  ];

  static Future<List<Product>> fetchProducts({
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products?limit=$limit&skip=$skip'),
      );
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        List<dynamic> list = data['products'];
        return list.map((item) => Product.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<List<Product>> fetchByCategory(
    String category, {
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      String apiCat = category.toLowerCase();
      if (apiCat.contains("womens")) apiCat = "womens-dresses";
      if (apiCat.contains("mens")) apiCat = "mens-shirts";
      if (apiCat.contains("kids")) apiCat = "tops";
      if (apiCat.contains("pants")) apiCat = "mens-pants";
      if (apiCat.contains("jackets")) apiCat = "mens-shoes";
      if (apiCat.contains("boards") || apiCat.contains("wetsuits"))
        apiCat = "sunglasses";

      final response = await http.get(
        Uri.parse(
          '$_baseUrl/products/category/$apiCat?limit=$limit&skip=$skip',
        ),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        List<dynamic> list = data['products'];
        if (list.isEmpty) return fetchProducts(skip: skip, limit: limit);
        return list.map((item) => Product.fromJson(item)).toList();
      } else {
        return fetchProducts(skip: skip, limit: limit);
      }
    } catch (e) {
      return fetchProducts(skip: skip, limit: limit);
    }
  }

  static List<Product> buildInstantSearchResults(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return [];

    final expandedTerms = _expandSearchTerms(normalizedQuery);
    final matches = _instantCatalog.where((product) {
      final haystack = '${product.name} ${product.brand} ${product.category}'
          .toLowerCase();
      return expandedTerms.any((term) => haystack.contains(term));
    }).toList();

    if (matches.isNotEmpty) {
      return matches;
    }

    return _instantCatalog.where((product) {
      final haystack = '${product.name} ${product.brand} ${product.category}'
          .toLowerCase();
      return haystack.contains(normalizedQuery);
    }).toList();
  }

  static List<String> _expandSearchTerms(String query) {
    final terms = query
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty)
        .toList();
    final expanded = <String>{query};

    for (final term in terms) {
      final normalized = term.toLowerCase();
      expanded.add(normalized);

      if (normalized.contains('saree') ||
          normalized.contains('dress') ||
          normalized.contains('kurti')) {
        expanded.add('saree');
        expanded.add('dress');
        expanded.add('kurti');
      }
      if (normalized.contains('shirt') || normalized.contains('top')) {
        expanded.add('shirt');
        expanded.add('top');
      }
      if (normalized.contains('shoe') ||
          normalized.contains('shoes') ||
          normalized.contains('sneaker')) {
        expanded.add('shoe');
        expanded.add('shoes');
      }
      if (normalized.contains('jacket') || normalized.contains('coat')) {
        expanded.add('jacket');
      }
      if (normalized.contains('pant') || normalized.contains('jean')) {
        expanded.add('pant');
        expanded.add('jean');
      }
      if (normalized.contains('lap') || normalized.contains('laptop')) {
        expanded.add('laptop');
        expanded.add('lap');
      }
      if (normalized.contains('key') || normalized.contains('keyboard')) {
        expanded.add('keyboard');
        expanded.add('key');
      }
      if (normalized.contains('ear') || normalized.contains('earbuds')) {
        expanded.add('earbuds');
        expanded.add('ear');
      }
    }

    return expanded.toList();
  }

  static Future<List<Product>> searchProducts(String query) async {
    if (query.isEmpty) return [];
    return buildInstantSearchResults(query);
  }
}
