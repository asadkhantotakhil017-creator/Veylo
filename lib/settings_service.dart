
import 'package:flutter/material.dart';

class VeyloSettings {
  static final ValueNotifier<ThemeMode> theme =
      ValueNotifier(ThemeMode.dark);

  static final ValueNotifier<Color> accent =
      ValueNotifier(Colors.deepPurpleAccent);

  static void setDark(bool enabled) {
    theme.value = enabled ? ThemeMode.dark : ThemeMode.light;
  }

  static void setColor(Color color) {
    accent.value = color;
  }
}
