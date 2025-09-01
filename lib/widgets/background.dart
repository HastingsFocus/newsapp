import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class BlackBackground extends StatelessWidget {
  final Widget child;
  const BlackBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: child,
    );
  }
}
