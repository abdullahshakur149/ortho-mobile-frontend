import 'package:flutter/material.dart';

class AppColors {
  // ===== PRIMARY & BRAND COLORS =====
  static const primary = Color(0xFF1E3A8A); // Deep professional blue
  static const primaryLight = Color(0xFF3B82F6); // Bright blue accent
  static const primaryDark = Color(0xFF1E40AF); // Darker blue for emphasis
  static const secondary = Color(0xFF0EA5E9); // Sky blue
  static const secondaryLight = Color(0xFF38BDF8); // Light sky blue
  static const accent = Color(0xFF06B6D4); // Cyan accent
  static const primaryContainer = Color(0xFFEFF6FF); // Very light blue
  static const onPrimaryContainer = Color(0xFF1E293B); // Slate for text

  // ===== BACKGROUND & SURFACE COLORS =====
  static const background = Color(0xFFF8FAFC); // Slate 50
  static const scaffoldBackground = Color(0xFFF1F5F9); // Slate 100
  static const darkScaffoldBackground = Color(0xFF0F172A); // Slate 900
  static const surface = Color(0xFFFFFFFF); // Pure white
  static const surfaceVariant = Color(0xFFF8FAFC); // Light surface
  static const cardBackground = Color(0xFFFFFFFF); // Card background

  // ===== STATUS & SEMANTIC COLORS =====
  static const error = Color(0xFFDC2626); // Red 600
  static const errorLight = Color(0xFFFEE2E2); // Red 50
  static const success = Color(0xFF059669); // Emerald 600
  static const successLight = Color(0xFFECFDF5); // Emerald 50
  static const warning = Color(0xFFD97706); // Amber 600
  static const warningLight = Color(0xFFFFFBEB); // Amber 50
  static const info = Color(0xFF2563EB); // Blue 600
  static const infoLight = Color(0xFFEFF6FF); // Blue 50

  // ===== TEXT COLORS =====
  static const textPrimary = Color(0xFF0F172A); // Slate 900
  static const textSecondary = Color(0xFF475569); // Slate 600
  static const textTertiary = Color(0xFF64748B); // Slate 500
  static const textLight = Color(0xFFFFFFFF); // White
  static const textLight70 = Color(0xB3FFFFFF); // White with 70% opacity
  static const onPrimary = Color(0xFFFFFFFF); // White
  static const onSurface = Color(0xFF0F172A); // Slate 900
  static const onSurfaceVariant = Color(0xFF475569); // Slate 600

  // ===== MEDICAL & DENTAL COLORS =====
  // Professional Blues
  static const blue = Color(0xFF2563EB); // Blue 600
  static const blueLight = Color(0xFF3B82F6); // Blue 500
  static const blueDark = Color(0xFF1D4ED8); // Blue 700
  static const blueAccent = Color(0xFF0EA5E9); // Sky 500
  static const blueGrey = Color(0xFF475569); // Slate 600
  static const indigo = Color(0xFF4F46E5); // Indigo 600

  // Dental Greens & Teals
  static const green = Color(0xFF059669); // Emerald 600
  static const greenLight = Color(0xFF10B981); // Emerald 500
  static const greenDark = Color(0xFF047857); // Emerald 700
  static const green700 = Color(0xFF047857); // Emerald 700
  static const teal = Color(0xFF0D9488); // Teal 600
  static const tealLight = Color(0xFF14B8A6); // Teal 500

  // Caution & Alert Colors
  static const red = Color(0xFFDC2626); // Red 600
  static const redLight = Color(0xFFEF4444); // Red 500
  static const redDark = Color(0xFFB91C1C); // Red 700
  static const red400 = Color(0xFFF87171); // Red 400
  static const orange = Color(0xFFD97706); // Amber 600
  static const orangeLight = Color(0xFFF59E0B); // Amber 500
  static const deepOrange = Color(0xFFEA580C); // Orange 600

  // Professional Purples
  static const purple = Color(0xFF7C3AED); // Violet 600
  static const purpleLight = Color(0xFF8B5CF6); // Violet 500

  // ===== GRAYSCALE COLORS =====
  static const grey = Color(0xFF6B7280); // Gray 500
  static const grey50 = Color(0xFFF9FAFB); // Gray 50
  static const grey100 = Color(0xFFF3F4F6); // Gray 100
  static const grey200 = Color(0xFFE5E7EB); // Gray 200
  static const grey300 = Color(0xFFD1D5DB); // Gray 300
  static const grey400 = Color(0xFF9CA3AF); // Gray 400
  static const grey500 = Color(0xFF6B7280); // Gray 500
  static const grey600 = Color(0xFF4B5563); // Gray 600
  static const grey700 = Color(0xFF374151); // Gray 700
  static const grey800 = Color(0xFF1F2937); // Gray 800
  static const grey900 = Color(0xFF111827); // Gray 900

  // ===== UTILITY COLORS =====
  static const white = Color(0xFFFFFFFF); // Pure white
  static const black = Color(0xFF000000); // Pure black
  static const transparent = Color(0x00000000); // Transparent
  static const shadow = Color(0x1A000000); // Subtle shadow
  static const overlay = Color(0x80000000); // Overlay for modals

  // ===== INPUT & FORM COLORS =====
  static const inputBackground = Color(0xFFF8FAFC); // Slate 50
  static const inputBackgroundDark = Color(0xFF1E293B); // Slate 800
  static const inputBorder = Color(0xFFE2E8F0); // Slate 200
  static const inputBorderFocused = Color(0xFF3B82F6); // Blue 500
  static const inputBorderError = Color(0xFFDC2626); // Red 600

  // ===== GRADIENT COLORS =====
  static const gradientPrimary = LinearGradient(
    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientSecondary = LinearGradient(
    colors: [Color(0xFF0EA5E9), Color(0xFF38BDF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientSuccess = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientError = LinearGradient(
    colors: [Color(0xFFDC2626), Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
