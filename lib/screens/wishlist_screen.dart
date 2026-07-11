import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';
import '../models/product.dart';
import '../widget/product_card.dart';

class WishlistScreen extends StatefulWidget {
  final bool showBottomNavBar;

  const WishlistScreen({super.key, this.showBottomNavBar = true});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Product>>(
      valueListenable: wishlistNotifier,
      builder: (context, currentWishlist, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            foregroundColor: Colors.black,
            centerTitle: true,
            title: Text(
              'Whistlist',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            actions: [
              const Icon(Icons.search, color: Colors.black),
              const SizedBox(width: 16),
            ],
          ),
          body: currentWishlist.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.favorite_border,
                        size: 60,
                        color: AppColors.grey,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No favorites yet',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: currentWishlist.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.52,
                  ),
                  itemBuilder: (_, i) => ProductCard(product: currentWishlist[i]),
                ),
        );
      },
    );
  }
}
