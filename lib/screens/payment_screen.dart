import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../models/product.dart';
import '../data/dummy_data.dart';
import 'card_payment_screen.dart';
import 'upi_payment_screen.dart';
import 'net_banking_screen.dart';

class PaymentScreen extends StatefulWidget {
  final double amount;
  final String orderTitle;
  final String? imageUrl;
  final String? brandName;
  final dynamic originalProduct; // Can be Product or null (for cart)

  const PaymentScreen({
    super.key,
    required this.amount,
    required this.orderTitle,
    this.imageUrl,
    this.brandName,
    this.originalProduct,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedMethod = 0; // 0: Card, 1: UPI, 2: Net Banking, 3: COD

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black,
        title: Text('Checkout',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order Summary',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.lightGrey),
              ),
              child: Row(
                children: [
                  if (widget.imageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(widget.imageUrl!, width: 80, height: 80, fit: BoxFit.cover),
                    )
                  else
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.lightGrey,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.shopping_bag_outlined, color: Colors.grey),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.orderTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        if (widget.brandName != null)
                          Text(widget.brandName!,
                              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 8),
                        Text('₹${widget.amount.toStringAsFixed(2)}',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold, color: AppColors.priceRed)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text('Payment Method',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _paymentOption(0, Icons.credit_card, 'Credit / Debit Card'),
            _paymentOption(1, Icons.account_balance_wallet_outlined, 'UPI (Google Pay, PhonePe)'),
            _paymentOption(2, Icons.account_balance, 'Net Banking'),
            _paymentOption(3, Icons.money, 'Cash on Delivery'),
            const SizedBox(height: 40),
            _priceRow('Subtotal', '₹${widget.amount.toStringAsFixed(2)}'),
            _priceRow('Shipping Fee', '₹0.00'),
            const Divider(height: 30),
            _priceRow('Total Amount', '₹${widget.amount.toStringAsFixed(2)}', isTotal: true),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.lightGrey)),
        ),
        child: ElevatedButton(
          onPressed: _onPayNow,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text('PAY NOW',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
        ),
      ),
    );
  }

  void _onPayNow() {
    final amount = widget.amount;
    if (_selectedMethod == 0) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => CardPaymentScreen(amount: amount)));
    } else if (_selectedMethod == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => UpiPaymentScreen(amount: amount)));
    } else if (_selectedMethod == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => NetBankingScreen(amount: amount)));
    } else {
      _finalizeOrder();
    }
  }

  void _finalizeOrder() {
    // Add to My Orders using centralized helper
    if (widget.originalProduct != null) {
      addOrder(widget.originalProduct);
    } else {
      // If it was a cart checkout
      for (var item in cartItems.where((c) => c.selected).toList()) {
        // Converting CartItem to Product for history
        addOrder(Product(
          brand: item.brand,
          name: item.name,
          price: item.price,
          oldPrice: item.oldPrice,
          discount: item.discount,
          rating: 4.5,
          reviews: 100,
          image: item.image,
        ));
      }
      clearCart();
    }
    
    _showCODSuccess();
  }

  void _showCODSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delivery_dining_rounded, color: Colors.orange, size: 80),
            const SizedBox(height: 20),
            Text('Order Confirmed!',
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('Our delivery partner "Ansh" will reach you soon.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentOption(int index, IconData icon, String title) {
    final isSelected = _selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.lightGrey, width: isSelected ? 1.5 : 1),
          color: isSelected ? AppColors.primary.withValues(alpha: 0.02) : Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, size: 24, color: isSelected ? AppColors.primary : Colors.black87),
            const SizedBox(width: 16),
            Text(title, 
                style: GoogleFonts.poppins(
                    fontSize: 14, 
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? AppColors.primary : Colors.black87)),
            const Spacer(),
            Icon(isSelected ? Icons.check_circle : Icons.radio_button_off, 
                size: 20, color: isSelected ? AppColors.primary : Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: isTotal ? 16 : 14,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: isTotal ? 18 : 14,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.bold,
                  color: isTotal ? AppColors.priceRed : Colors.black)),
        ],
      ),
    );
  }
}
