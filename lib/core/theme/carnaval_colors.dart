import 'package:flutter/material.dart';

class CarnavalColors {
  CarnavalColors._();

  static const Color ink = Color(0xFF100514);
  static const Color night = Color(0xFF190821);
  static const Color plum = Color(0xFF2B0C3A);
  static const Color wine = Color(0xFF4A0F32);
  static const Color magenta = Color(0xFFFF2E88);
  static const Color pink = Color(0xFFFF74B7);
  static const Color orange = Color(0xFFFF7A18);
  static const Color gold = Color(0xFFFFD23F);
  static const Color teal = Color(0xFF14D8C4);
  static const Color lime = Color(0xFFB8FF3C);
  static const Color cream = Color(0xFFFFF8EE);
  static const Color muted = Color(0xFFBEACC7);
  static const Color glass = Color(0x1AFFFFFF);
  static const Color glassStrong = Color(0x26FFFFFF);
  static const Color border = Color(0x33FFFFFF);

  static const LinearGradient carnival = LinearGradient(
    colors: [magenta, orange, gold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunset = LinearGradient(
    colors: [Color(0xFFFF4D9D), Color(0xFFFF7A18), Color(0xFFFFD23F)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient nightGlow = LinearGradient(
    colors: [Color(0xFF2B0C3A), Color(0xFF14061B), Color(0xFF100514)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient tealGlow = LinearGradient(
    colors: [teal, Color(0xFF2FB7FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
