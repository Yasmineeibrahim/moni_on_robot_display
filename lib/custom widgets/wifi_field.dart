import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class WifiField extends StatelessWidget {
  final String hint;
  final bool obscure;
  final ValueChanged<String> onChanged;

  /// Optional widget at the end of the field (e.g. a show/hide eye).
  final Widget? suffix;

  const WifiField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.obscure = false,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: obscure,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: onChanged,
      style: GoogleFonts.inter(
        fontSize: 30,
        fontWeight: FontWeight.w500,
        color: AppColors.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        suffixIcon: suffix,
        hintStyle: GoogleFonts.inter(
          fontSize: 30,
          color: AppColors.borderGrey,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.borderGrey, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.red, width: 2),
        ),
      ),
    );
  }
}
