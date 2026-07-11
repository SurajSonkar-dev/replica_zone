import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // New Order: Home, Category, Account, My Cart
    final items = [
      {
        'activeIcon': Icons.home,
        'inactiveIcon': Icons.home_outlined,
        'label': 'Home'
      },
      {
        'activeIcon': Icons.category,
        'inactiveIcon': Icons.category_outlined,
        'label': 'Category'
      },
      {
        'activeIcon': Icons.person,
        'inactiveIcon': Icons.person_outline,
        'label': 'Account'
      },
      {
        'activeIcon': Icons.shopping_bag,
        'inactiveIcon': Icons.shopping_bag_outlined,
        'label': 'My Cart'
      },
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final selected = i == currentIndex;
          // All items get Blue color on selection as requested
          const activeColor = Colors.blue;
          
          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  (selected ? items[i]['activeIcon'] : items[i]['inactiveIcon']) as IconData,
                  color: selected ? activeColor : AppColors.grey,
                  size: 26,
                ),
                const SizedBox(height: 4),
                Text(
                  items[i]['label'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: selected ? activeColor : AppColors.grey,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
