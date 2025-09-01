import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

class AppStyles {
  static TextStyle headline(WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return TextStyle(
      fontFamily: settings.fontFamily,
      fontSize: settings.fontSize + 6,
      fontWeight: FontWeight.bold,
      color: AppColors.textPrimary,
    );
  }

  static TextStyle body(WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return TextStyle(
      fontFamily: settings.fontFamily,
      fontSize: settings.fontSize,
      fontWeight: FontWeight.normal,
      color: AppColors.textPrimary,
    );
  }

  static TextStyle bodyBold(WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return TextStyle(
      fontFamily: settings.fontFamily,
      fontSize: settings.fontSize,
      fontWeight: FontWeight.bold,
      color: AppColors.textPrimary,
    );
  }

  static TextStyle caption(WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return TextStyle(
      fontFamily: settings.fontFamily,
      fontSize: settings.fontSize - 2,
      color: AppColors.textSecondary,
    );
  }
}
