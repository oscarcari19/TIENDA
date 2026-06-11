import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double full = 100.0;

  // Cards modernas — inspiradas en Rappi / Uber Eats
  static const card = BorderRadius.all(Radius.circular(xl));
  // Botones más redondeados para look premium
  static const button = BorderRadius.all(Radius.circular(lg));
  // Inputs con más radio para coherencia
  static const input = BorderRadius.all(Radius.circular(lg));
  static const chip = BorderRadius.all(Radius.circular(full));
  static const bottomSheet = BorderRadius.only(
    topLeft: Radius.circular(xxxl),
    topRight: Radius.circular(xxxl),
  );
}
