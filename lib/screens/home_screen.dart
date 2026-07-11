import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';
import '../models/product.dart';
import '../widget/category_circle.dart';
import '../widget/product_card.dart';
import '../widget/bottom_nav_bar.dart';
import '../widget/promo_carousel.dart';
import '../services/api_service.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'all_categories_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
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

    final newProducts = await ApiService.fetchProducts(skip: _skip, limit: _limit);

    if (mounted) {
      setState(() {
        _products.addAll(newProducts);
        _products.shuffle(); 
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreProducts() async {
    setState(() {
      _isLoading = true;
      _skip += _limit;
    });

    var newProducts = await ApiService.fetchProducts(skip: _skip, limit: _limit);

    if (newProducts.isEmpty) {
      _skip = 0;
      newProducts = await ApiService.fetchProducts(skip: _skip, limit: _limit);
    }

    if (mounted) {
      setState(() {
        _products.addAll(newProducts);
        _isLoading = false;
      });
    }
  }

  void _onNavTap(int i) {
    setState(() => _navIndex = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _navIndex,
          children: [
            _buildHomeBody(),
            const AllCategoriesScreen(),
            const ProfileScreen(showBottomNavBar: false),
            const CartScreen(showBottomNavBar: false),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: _navIndex, onTap: _onNavTap),
    );
  }

  Widget _buildHomeBody() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  ),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: AppColors.grey),
                        const SizedBox(width: 8),
                        Text('Search',
                            style: GoogleFonts.poppins(
                                color: AppColors.grey, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.qr_code_scanner, size: 26),
              const SizedBox(width: 12),
              ValueListenableBuilder<int>(
                valueListenable: notificationCount,
                builder: (context, count, _) {
                  return Stack(
                    children: [
                      const Icon(Icons.notifications_none, size: 28),
                      if (count > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: CircleAvatar(
                            radius: 8,
                            backgroundColor: AppColors.priceRed,
                            child: Text('$count',
                                style: GoogleFonts.poppins(
                                    fontSize: 10, color: Colors.white)),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              const PromoCarousel(),
              const SizedBox(height: 20),
              _sectionHeader('Shop by Category'),
              const SizedBox(height: 12),
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, index) => const SizedBox(width: 16),
                  itemBuilder: (_, i) => CategoryCircle(
                    title: categories[i]['title']!,
                    image: categories[i]['image']!,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _sectionHeader('All Deals & Products'),
              const SizedBox(height: 12),
              
              _products.isEmpty && _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _products.length + (_isLoading ? 1 : 0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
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
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style:
            GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AllCategoriesScreen()),
          ),
          child: Text('See All',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey)),
        ),
      ],
    );
  }
}
