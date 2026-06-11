import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Marca principal (verde) ──────────────────────────────────────
  static const primary = Color(0xFF16A34A);
  static const primaryDark = Color(0xFF15803D);
  static const primaryDeep = Color(0xFF0B3D24);
  static const secondary = Color(0xFF22C55E);
  static const primaryLight = Color(0xFFDCFCE7);
  static const primaryMid = Color(0xFFBBF7D0);

  // ── Gradientes de marca ──────────────────────────────────────────
  static const gradientStart = Color(0xFF16A34A);
  static const gradientEnd = Color(0xFF22C55E);
  static const gradientDark = Color(0xFF0B3D24);

  // ── Superficies ──────────────────────────────────────────────────
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF1F5F9);

  // ── Textos ───────────────────────────────────────────────────────
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const textHint = Color(0xFF94A3B8);

  // ── Bordes ───────────────────────────────────────────────────────
  static const border = Color(0xFFE2E8F0);
  static const borderLight = Color(0xFFF1F5F9);

  // ── Feedback ─────────────────────────────────────────────────────
  static const warning = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFFEF3C7);
  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFFEE2E2);
  static const info = Color(0xFF0EA5E9);
  static const infoLight = Color(0xFFE0F2FE);

  // ── Sombras ──────────────────────────────────────────────────────
  static const cardShadow = Color(0x0A0F172A);
  static const cardShadowMd = Color(0x140F172A);

  // ── Estados de pedido (semánticos, se mantienen) ─────────────────
  static const statusPending = Color(0xFFF59E0B);
  static const statusPreparing = Color(0xFF0EA5E9);
  static const statusOnWay = Color(0xFF8B5CF6);
  static const statusDelivered = Color(0xFF16A34A);
  static const statusCancelled = Color(0xFFEF4444);
}
