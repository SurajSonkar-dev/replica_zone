import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';
import 'orders_screen.dart';
import 'address_screen.dart';
import 'bank_accounts_screen.dart';
import 'help_center_screen.dart';
import 'wishlist_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool showBottomNavBar;
  const ProfileScreen({super.key, this.showBottomNavBar = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black,
        centerTitle: true,
        title: Text('Profile',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),
          _profileHeader(),
          const SizedBox(height: 20),
          _menuItem(Icons.shopping_bag_outlined, 'My Orders', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersScreen()));
          }),
          _menuItem(Icons.location_on_outlined, 'Shipping Address', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressScreen()));
          }),
          _menuItem(Icons.account_balance_outlined, 'Linked Banks', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const BankAccountsScreen()));
          }),
          _menuItem(Icons.favorite_border, 'My Wishlist', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistScreen()));
          }),
          _menuItem(Icons.help_outline, 'Help Center & FAQ', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpCenterScreen()));
          }),
          _menuItem(Icons.settings_outlined, 'Settings', () => _showSettingsSheet()),
          _menuItem(Icons.logout, 'Logout', () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          }, isDestructive: true),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _profileHeader() {
    return Column(
      children: [
        const CircleAvatar(
          radius: 42,
          backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
        ),
        const SizedBox(height: 12),
        Text('Ansh Sharma', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text('ansh.dev@gmail.com', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey)),
      ],
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.black87),
      title: Text(title, style: GoogleFonts.poppins(fontSize: 14, color: isDestructive ? Colors.red : Colors.black87)),
      trailing: isDestructive ? null : const Icon(Icons.chevron_right, size: 20, color: AppColors.grey),
      onTap: onTap,
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Settings', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Change Theme (Light/Dark)'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.no_accounts_outlined, color: Colors.red),
              title: const Text('Deactivate Account', style: TextStyle(color: Colors.red)),
              onTap: () => _confirmDeactivation(),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeactivation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deactivate Account?'),
        content: const Text('Are you sure you want to deactivate? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(onPressed: () {}, child: const Text('DEACTIVATE', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}
