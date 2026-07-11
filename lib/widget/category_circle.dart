import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class CategoryCircle extends StatelessWidget {
  final String title;
  final String image;

  const CategoryCircle({super.key, required this.title, required this.image});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: AppColors.lightGrey,
          backgroundImage: NetworkImage(image),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
        ),
      ],
    );
  }
}
