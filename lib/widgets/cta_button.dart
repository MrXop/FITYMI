import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CtaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool secondary;

  const CtaButton({super.key, required this.label, this.onPressed, this.secondary = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: secondary ? kColorBackground : kColorPrimary,
          foregroundColor: secondary ? kColorTextMid : Colors.white,
          side: secondary ? const BorderSide(color: kColorBorder, width: 1.5) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: secondary ? 0 : 2,
        ),
        child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
