import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class NetBankingScreen extends StatefulWidget {
  final double amount;
  const NetBankingScreen({super.key, required this.amount});

  @override
  State<NetBankingScreen> createState() => _NetBankingScreenState();
}

class _NetBankingScreenState extends State<NetBankingScreen> {
  String? _selectedBank;

  final List<Map<String, String>> _banks = [
    {'name': 'State Bank of India', 'logo': '🏦'},
    {'name': 'HDFC Bank', 'logo': '🏦'},
    {'name': 'ICICI Bank', 'logo': '🏦'},
    {'name': 'Axis Bank', 'logo': '🏦'},
    {'name': 'Kotak Mahindra Bank', 'logo': '🏦'},
    {'name': 'Punjab National Bank', 'logo': '🏦'},
    {'name': 'Bank of Baroda', 'logo': '🏦'},
    {'name': 'Canara Bank', 'logo': '🏦'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black,
        title: Text('Net Banking',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search your bank',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _banks.length,
              itemBuilder: (context, index) {
                final bank = _banks[index];
                final isSelected = _selectedBank == bank['name'];
                return ListTile(
                  leading: Text(bank['logo']!, style: const TextStyle(fontSize: 24)),
                  title: Text(bank['name']!, style: GoogleFonts.poppins(fontSize: 14)),
                  trailing: Radio<String>(
                    value: bank['name']!,
                    groupValue: _selectedBank,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _selectedBank = v),
                  ),
                  onTap: () => setState(() => _selectedBank = bank['name']),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _selectedBank != null ? () => _proceed() : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text('PROCEED TO BANK',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
        ),
      ),
    );
  }

  void _proceed() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text('Redirecting to ${_selectedBank} securely...',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('SIMULATE SUCCESS'),
            ),
          ],
        ),
      ),
    );
  }
}
