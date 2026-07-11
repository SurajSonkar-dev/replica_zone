import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';
import '../models/cart_item.dart';
import 'payment_screen.dart';

class CartScreen extends StatefulWidget {
  final bool showBottomNavBar;

  const CartScreen({super.key, this.showBottomNavBar = true});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CartItem>>(
      valueListenable: cartItemsNotifier,
      builder: (context, currentCart, _) {
        double total = currentCart
            .where((c) => c.selected)
            .fold(0, (sum, c) => sum + c.price * c.qty);

        int selectedCount = currentCart.where((c) => c.selected).length;

        // Group items by brand
        final brands = <String>[];
        for (var item in currentCart) {
          if (!brands.contains(item.brand)) brands.add(item.brand);
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            foregroundColor: Colors.black,
            centerTitle: true,
            title: Text(
              'My Cart',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            actions: [
              const Icon(Icons.search, color: Colors.black),
              const SizedBox(width: 12),
              ValueListenableBuilder<int>(
                valueListenable: notificationCount,
                builder: (context, count, _) {
                  return Stack(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.notifications_none),
                      ),
                      if (count > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: CircleAvatar(
                            radius: 8,
                            backgroundColor: AppColors.priceRed,
                            child: Text(
                              '$count',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: currentCart.isEmpty
              ? _emptyState()
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          ...brands.map((brand) {
                            final items = currentCart
                                .where((c) => c.brand == brand)
                                .toList();
                            final allSelected = items.every((c) => c.selected);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _checkbox(allSelected, () {
                                      setState(() {
                                        for (var c in items) {
                                          c.selected = !allSelected;
                                        }
                                        notifyCartChanged();
                                      });
                                    }),
                                    const SizedBox(width: 8),
                                    Text(
                                      brand,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                ...items.map(_cartTile),
                                const Divider(height: 24),
                              ],
                            );
                          }),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.voucherBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.discount_outlined,
                                  color: AppColors.priceRed,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Enter voucher code or promo here',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: Colors.black45),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    // Checkout bar
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: AppColors.border, width: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          _checkbox(
                            currentCart.every((c) => c.selected),
                            () => setState(() {
                              final all = currentCart.every((c) => c.selected);
                              for (var c in currentCart) {
                                c.selected = !all;
                              }
                              notifyCartChanged();
                            }),
                          ),
                          const SizedBox(width: 6),
                          Text('All', style: GoogleFonts.poppins(fontSize: 13)),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${total.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Price details',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.priceRed,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          ElevatedButton(
                            onPressed: selectedCount > 0
                                ? () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PaymentScreen(
                                          amount: total,
                                          orderTitle: "Cart Purchase ($selectedCount items)",
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'CHECKOUT ($selectedCount)',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('Your cart is empty',
              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _cartTile(CartItem c) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, left: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _checkbox(c.selected, () {
             setState(() {
               c.selected = !c.selected;
               notifyCartChanged();
             });
          }),
          const SizedBox(width: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              c.image,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.brand,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          removeProductFromCart(c);
                        });
                      },
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
                Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Color: ${c.color} - Size: ${c.size}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '₹${c.price}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.priceRed,
                      ),
                    ),
                    if (c.discount > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        '₹${c.oldPrice.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.black38,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '-${c.discount}%',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.priceRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) => ListView.builder(
                            shrinkWrap: true,
                            itemCount: 10,
                            itemBuilder: (context, index) {
                              final q = index + 1;
                              return ListTile(
                                title: Text('$q'),
                                onTap: () {
                                  setState(() {
                                    c.qty = q;
                                    notifyCartChanged();
                                  });
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'pcs: ${c.qty}',
                              style: GoogleFonts.poppins(fontSize: 11),
                            ),
                            const Icon(Icons.keyboard_arrow_down, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkbox(bool value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: value ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: value ? AppColors.primary : AppColors.grey,
            width: 1.5,
          ),
        ),
        child: value
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : null,
      ),
    );
  }
}
