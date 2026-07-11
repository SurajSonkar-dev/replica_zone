import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';
import '../models/product.dart';
import '../widget/product_card.dart';
import '../services/api_service.dart';

class AllCategoriesScreen extends StatefulWidget {
  const AllCategoriesScreen({super.key});

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen> {
  int _selectedCategoryIndex = 0;
  final List<Product> _products = [];
  bool _isLoading = false;
  int _skip = 0;
  final int _limit = 20;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadInitialProducts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 400) {
      if (!_isLoading) {
        _loadMoreProducts();
      }
    }
  }

  Future<void> _loadInitialProducts() async {
    setState(() {
      _isLoading = true;
      _products.clear();
      _skip = 0;
    });

    final catName = categories[_selectedCategoryIndex]['title']!;
    final newProducts = await ApiService.fetchByCategory(catName, skip: _skip, limit: _limit);

    if (mounted) {
      setState(() {
        _products.addAll(newProducts);
        _isLoading = false;
        // Circular logic: always has more, even if API is empty
        if (newProducts.isEmpty) {
           _skip = 0; // restart
        }
      });
    }
  }

  Future<void> _loadMoreProducts() async {
    setState(() {
      _isLoading = true;
      _skip += _limit;
    });

    final catName = categories[_selectedCategoryIndex]['title']!;
    var newProducts = await ApiService.fetchByCategory(catName, skip: _skip, limit: _limit);

    // Loop logic: if no more products in this page, restart from beginning
    if (newProducts.isEmpty) {
      _skip = 0;
      newProducts = await ApiService.fetchByCategory(catName, skip: _skip, limit: _limit);
    }

    if (mounted) {
      setState(() {
        _products.addAll(newProducts);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = categories[_selectedCategoryIndex];
    final subcategories = selectedCategory['subcategories'] as List<String>;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black,
        title: Text(
          'Shop by Category',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Row(
        children: [
          // Left Side: Main Categories
          Container(
            width: 100,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(right: BorderSide(color: Colors.grey[200]!)),
            ),
            child: ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = _selectedCategoryIndex == index;

                return GestureDetector(
                  onTap: () {
                    if (_selectedCategoryIndex != index) {
                      setState(() {
                        _selectedCategoryIndex = index;
                      });
                      _loadInitialProducts();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : Colors.transparent,
                      border: isSelected
                          ? const Border(
                              left: BorderSide(color: AppColors.primary, width: 4))
                          : null,
                    ),
                    child: Column(
                      children: [
                        Image.network(
                          category['image']!,
                          width: 30,
                          height: 30,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.category_outlined),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category['title']!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected ? AppColors.primary : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Right Side: Subcategories and Products
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    '${selectedCategory['title']} Collections',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Subcategories List
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: subcategories.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(
                            subcategories[index],
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          onPressed: () {},
                          backgroundColor: AppColors.lightGrey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const Divider(height: 32),

                // Infinite Products Grid
                Expanded(
                  child: _products.isEmpty && _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : GridView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _products.length + (_isLoading ? 1 : 0),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.52,
                          ),
                          itemBuilder: (context, index) {
                            if (index < _products.length) {
                              return ProductCard(product: _products[index]);
                            } else {
                              return const Center(child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(),
                              ));
                            }
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
