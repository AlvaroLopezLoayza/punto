import 'package:flutter/material.dart';

/// Flowery garden color palette for the app.
/// Light Mode: Soft pastels inspired by a spring garden.
/// Dark Mode: "Garden at Night" - moonlit atmosphere with bioluminescent accents.
class AppColors {
  AppColors._();

  // Primary Colors - Garden Green (Enhanced for better contrast)
  static const Color primary = Color(0xFF7CB342); // Darker for better button contrast
  static const Color primaryLight = Color(0xFFDCEDC8);
  static const Color primaryDark = Color(0xFF558B2F);
  static const Color onPrimary = Colors.white;

  // Secondary Colors - Rose Pink
  static const Color secondary = Color(0xFFF8BBD9);
  static const Color secondaryLight = Color(0xFFFCE4EC);
  static const Color secondaryDark = Color(0xFFC48B9F);
  static const Color onSecondary = Color(0xFF33691E);

  // Accent Colors
  static const Color accent = Color(0xFFE1BEE7); // Lavender
  static const Color accentAlt = Color(0xFFB2DFDB); // Mint

  // Surface Colors
  static const Color surface = Color(0xFFFFFDE7); // Cream
  static const Color surfaceVariant = Color(0xFFFFF8E1); // Soft cream
  static const Color background = Color(0xFFFFFDF5); // Light cream

  // Text Colors
  static const Color onSurface = Color(0xFF33691E); // Forest green
  static const Color onSurfaceVariant = Color(0xFF558B2F); // Light forest
  static const Color textMuted = Color(0xFF7CB342); // Muted green

  // Semantic Colors
  static const Color error = Color(0xFFFF7043); // Soft coral
  static const Color errorDark = Color(0xFFC62828); // Dark red for better contrast
  static const Color errorLight = Color(0xFFFFCCBC);
  static const Color onError = Colors.white;
  static const Color success = Color(0xFF66BB6A);
  static const Color warning = Color(0xFFFFB74D);

  // Card Colors
  static const Color cardBackground = Colors.white;
  static const Color cardBorder = Color(0xFFE8F5E9);

  // Shadow
  static const Color shadow = Color(0x1A8BC34A);

  // Sunflower Icon Colors
  static const Color sunflowerPetal = Color(0xFFFFD54F); // Amber 300
  static const Color sunflowerCenter = Color(0xFF6D4C41); // Brown 600
  static const Color sunflowerAsterisk = Colors.white;

  // 🌙 Dark Mode Colors - "Garden at Night" Theme
  // Deep indigo night sky with moonlit atmosphere
  static const Color darkBackground = Color(0xFF0A0E27); // Deep midnight indigo
  static const Color darkSurface = Color(0xFF141937); // Moonlit indigo surface
  static const Color darkSurfaceVariant = Color(0xFF1C2347); // Elevated card surface
  
  // Bioluminescent primary - glowing teal/cyan (like fireflies)
  static const Color darkPrimary = Color(0xFF4ECDC4); // Bioluminescent cyan
  static const Color darkPrimaryLight = Color(0xFF2D9CDB); // Moonlit blue
  
  // Night-blooming flowers - soft violet/magenta
  static const Color darkSecondary = Color(0xFFB388FF); // Luminous violet
  static const Color darkSecondaryDark = Color(0xFF7C4DFF); // Deep purple bloom
  
  // Rich emerald greens (night foliage)
  static const Color darkAccent = Color(0xFF26A69A); // Deep teal
  static const Color darkAccentAlt = Color(0xFF00BFA5); // Bright emerald
  
  // Text colors - soft, easy on the eyes
  static const Color darkOnSurface = Color(0xFFE8EAF6); // Soft lavender white
  static const Color darkOnSurfaceVariant = Color(0xFFB0BEC5); // Muted blue-grey
  
  // Borders and dividers with enhanced visibility
  static const Color darkCardBorder = Color(0xFF2A3F5F); // Subtle blue border
  static const Color darkCardBorderBright = Color(0xFF3A5F7F); // Brighter border for emphasis
  static const Color darkCardBorderGlow = Color(0xFF4ECDC4); // Glowing accent border
  
  // Glow and shadow effects for dark mode
  static const Color darkGlow = Color(0x404ECDC4); // Cyan glow (25% opacity)
  static const Color darkGlowStrong = Color(0x804ECDC4); // Strong cyan glow (50% opacity)
  static const Color darkShadowGlow = Color(0x60B388FF); // Purple glow shadow (38% opacity)
  static const Color darkMoonlight = Color(0xFFADD8E6); // Light blue moonlight accent

  // Gradient for backgrounds
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFDF5),
      Color(0xFFFCE4EC),
    ],
  );

  // Gradient for buttons
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF9CCC65),
      Color(0xFF8BC34A),
    ],
  );

  // 🌌 Dark Mode Gradients - "Garden at Night"
  // Night sky gradient - deep indigo to violet
  static const LinearGradient darkBackgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A0E27), // Deep midnight indigo
      Color(0xFF1A1535), // Dark violet
      Color(0xFF141937), // Moonlit indigo
    ],
  );

  // Bioluminescent button gradient - glowing cyan to teal
  static const LinearGradient darkPrimaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4ECDC4), // Bright bioluminescent cyan
      Color(0xFF26A69A), // Deep teal
    ],
  );

  // Night bloom gradient - violet to magenta
  static const LinearGradient darkSecondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFB388FF), // Luminous violet
      Color(0xFF7C4DFF), // Deep purple bloom
    ],
  );

  // Card surface gradient with subtle depth
  static const LinearGradient darkCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1C2347), // Elevated surface
      Color(0xFF141937), // Deeper surface
    ],
  );
}
