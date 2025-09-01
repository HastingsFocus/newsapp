import 'package:flutter_riverpod/flutter_riverpod.dart';

class Settings {
  final double fontSize;
  final String fontFamily;

  Settings({required this.fontSize, required this.fontFamily});

  Settings copyWith({double? fontSize, String? fontFamily}) {
    return Settings(
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }
}

class SettingsNotifier extends StateNotifier<Settings> {
  SettingsNotifier() : super(Settings(fontSize: 16.0, fontFamily: 'Roboto'));

  // List of available fonts
  final List<String> availableFonts = [
    'Roboto',
    'Arial',
    'Times New Roman',
    'Courier New',
  ];

  // Increase font size
  void increaseFont() {
    state = state.copyWith(fontSize: state.fontSize + 2);
  }

  // Decrease font size
  void decreaseFont() {
    state = state.copyWith(fontSize: (state.fontSize - 2).clamp(12.0, 30.0));
  }

  // Cycle to next font family in the list
  void changeFontFamily() {
    int currentIndex = availableFonts.indexOf(state.fontFamily);
    int nextIndex = (currentIndex + 1) % availableFonts.length;
    state = state.copyWith(fontFamily: availableFonts[nextIndex]);
  }

  // Set a specific font
  void setFontFamily(String font) {
    if (availableFonts.contains(font)) {
      state = state.copyWith(fontFamily: font);
    }
  }
}

// Single provider for settings
final settingsProvider = StateNotifierProvider<SettingsNotifier, Settings>(
      (ref) => SettingsNotifier(),
);
