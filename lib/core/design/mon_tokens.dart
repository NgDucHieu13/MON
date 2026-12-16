import 'package:material_ui/material_ui.dart';

abstract final class MonColors {
  static const primary = Color(0xFFB8A8EF);
  static const cream = Color(0xFFFAF8F3);
  static const ink = Color(0xFF242424);
  static const mint = Color(0xFFCBE6DC);
  static const accent = Color(0xFF6952A1);
  static const white = Color(0xFFFFFFFF);

  static const outline = Color(0xFFE2DFD8);
  static const muted = Color(0xFF655F66);

  static const darkBackground = Color(0xFF19171D);
  static const darkSurface = Color(0xFF242129);
  static const darkInk = Color(0xFFF5F1F7);
  static const darkMuted = Color(0xFFCEC5D3);
  static const darkOutline = Color(0xFF49434F);
  static const cameraBackground = Color(0xFF242424);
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
