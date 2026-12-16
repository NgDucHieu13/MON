import 'package:material_ui/material_ui.dart';

abstract final class MonColors {
  static const primary = Color(0xFF1071EE);
  static const cream = Color(0xFFFFFFFF);
  static const ink = Color(0xFF172C52);
  static const mint = Color(0xFFDBEEFF);
  static const accent = Color(0xFF095FC8);
  static const white = Color(0xFFFFFFFF);

  static const outline = Color(0xFFE2E9F2);
  static const muted = Color(0xFF5B6B84);

  static const darkBackground = Color(0xFF07101D);
  static const darkSurface = Color(0xFF111F33);
  static const darkInk = Color(0xFFF1F6FF);
  static const darkMuted = Color(0xFFAEC1DC);
  static const darkOutline = Color(0xFF2C405C);
  static const cameraBackground = Color(0xFF060F1C);
}

abstract final class MonSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double page = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double maxContentWidth = 560;
}

abstract final class MonRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 999;
}

abstract final class MonSize {
  static const double minTap = 48;
  static const double cameraButton = 56;
}
