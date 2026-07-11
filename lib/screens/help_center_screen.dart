import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black,
        title: Text('Help Center',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Frequently Asked Questions',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _faqItem('How can I track my order?', 'You can track your order in the "My Orders" section of your profile.'),
          _faqItem('What is the return policy?', 'We offer a 7-day easy return policy for all fashion and lifestyle products.'),
          _faqItem('How to add a new address?', 'Go to Profile > Shipping Address and click on "Add New Address".'),
          _faqItem('Is payment secure?', 'Yes, all payments are processed through 256-bit encrypted gateways.'),
          const SizedBox(height: 30),
          Text('About UniKart',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'UniKart is India\'s fastest growing e-commerce platform providing quality products at wholesale prices. We aim to empower millions of users with infinite browsing and secure payments.',
              style: GoogleFonts.poppins(fontSize: 13, height: 1.6, color: Colors.blue[900]),
            ),
          ),
          const SizedBox(height: 40),
          Center(
            child: Text('App Version 1.0.0 (Stable)',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _faqItem(String question, String answer) {
    return ExpansionTile(
      title: Text(question, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(answer, style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54)),
        ),
      ],
    );
  }
}
