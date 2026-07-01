import 'package:flutter/material.dart';

/// Semua token warna Spesta — dark-first design system.
/// Referensi: design (1).md Section 2.
class AppColors {
  AppColors._();

  // ── Background ──
  static const Color background = Color(0xFF0A0A0A);
  static const Color surface = Color(0xFF111111);
  static const Color surface2 = Color(0xFF161616);
  static const Color surface3 = Color(0xFF1A1A1A);
  static const Color topBar = Color(0xFF0D0D0D);

  // ── Border ──
  static const Color border = Color(0x0FFFFFFF); // rgba(255,255,255,0.06)
  static const Color borderGreen = Color(0x4000E676); // rgba(0,230,118,0.25)

  // ── Semantik: Hijau ──
  static const Color green = Color(0xFF00E676);
  static const Color greenDim = Color(0xFF00C853);
  static const Color greenMuted = Color(0xFF1B3A26);
  static const Color greenGlow = Color(0x2E00E676); // rgba(0,230,118,0.18)
  static const Color greenBgAccent = Color(0x0A00E676); // rgba(0,230,118,0.04)
  static const Color greenBgSubtle = Color(0x0800E676); // rgba(0,230,118,0.03)
  static const Color greenBgSidebar = Color(0x0F00E676); // rgba(0,230,118,0.06)

  // ── Semantik: Merah ──
  static const Color red = Color(0xFFEF5350);
  static const Color redMuted = Color(0xFF3A1B1B);

  // ── Teks ──
  static const Color textPrimary = Color(0xFFF0F0F0);
  static const Color textSecondary = Color(0xFF888888);
  static const Color textMuted = Color(0xFF555555);

  // ── Kategori Transaksi ──
  static const Color catFood = Color(0xFF00E676);
  static const Color catTransport = Color(0xFF60A5FA);
  static const Color catHotel = Color(0xFFA78BFA);
  static const Color catTicket = Color(0xFFFBBF24);

  // ── Kategori Background (12% opacity) ──
  static Color catFoodBg = const Color(0xFF00E676).withValues(alpha: 0.12);
  static Color catTransportBg = const Color(0xFF3B82F6).withValues(alpha: 0.12);
  static Color catHotelBg = const Color(0xFFA855F7).withValues(alpha: 0.12);
  static Color catTicketBg = const Color(0xFFF59E0B).withValues(alpha: 0.12);

  // ── Avatar Background (15% opacity) ──
  static Color avatarGreen = const Color(0xFF00E676).withValues(alpha: 0.15);
  static Color avatarBlue = const Color(0xFF60A5FA).withValues(alpha: 0.15);
  static Color avatarYellow = const Color(0xFFFBBF24).withValues(alpha: 0.15);
  static Color avatarPurple = const Color(0xFFA78BFA).withValues(alpha: 0.15);

  /// Daftar warna avatar untuk di-cycle berdasarkan index
  static final List<Color> avatarColors = [green, catTransport, catTicket, catHotel];
  static final List<Color> avatarBgColors = [avatarGreen, avatarBlue, avatarYellow, avatarPurple];
}
