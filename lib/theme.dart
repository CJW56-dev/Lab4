
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'models.dart';

// ======================= APP COLOURS =======================

class AppColors {
  // Dark mode
  static const bg = Color(0xFF0B0B0E);
  static const surface = Color(0xFF141418);
  static const surfaceHigh = Color(0xFF1D1D23);
  static const line = Color(0x1AFFFFFF);

  // Light mode
  static const lightBg = Color(0xFFF8F6FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceHigh = Color(0xFFF0ECF5);
  static const lightLine = Color(0x1A17131D);

  // Brand colour
  static const brand = Color(0xFFB8A1E3);
}

// ======================= FONTS =======================

const _serifFamily = 'Georgia';
const _serifFallback = ['serif', 'Noto Serif', 'Times New Roman'];

TextStyle serif(
    double size, {
      FontWeight weight = FontWeight.w700,
      FontStyle? style,
      Color? color,
      double height = 1.08,
    }) =>
    TextStyle(
      fontFamily: _serifFamily,
      fontFamilyFallback: _serifFallback,
      fontSize: size,
      fontWeight: weight,
      fontStyle: style,
      color: color,
      height: height,
      letterSpacing: -0.4,
    );

// ======================= COLOUR HELPERS =======================

Color onColor(Color c) =>
    ThemeData.estimateBrightnessForColor(c) == Brightness.dark
        ? Colors.white
        : const Color(0xFF111114);

Color readable(Color c) =>
    c.computeLuminance() < 0.15
        ? Color.lerp(c, Colors.white, 0.4)!
        : c;

// ======================= APP THEME =======================

ThemeData appTheme(
    Color accent, {
      Brightness brightness = Brightness.dark,
    }) {
  final isDark = brightness == Brightness.dark;
  final on = onColor(accent);

  final bg = isDark ? AppColors.bg : AppColors.lightBg;
  final surface = isDark ? AppColors.surface : AppColors.lightSurface;
  final surfaceHigh =
  isDark ? AppColors.surfaceHigh : AppColors.lightSurfaceHigh;
  final line = isDark ? AppColors.line : AppColors.lightLine;

  final textColor =
  isDark ? Colors.white : const Color(0xFF211D27);

  final mutedColor =
  isDark ? Colors.white60 : const Color(0xFF77717F);

  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: brightness,
  ).copyWith(
    primary: accent,
    onPrimary: on,
    surface: surface,
    onSurface: textColor,
    surfaceContainerHigh: surfaceHigh,
    surfaceContainerHighest: surfaceHigh,
    outlineVariant: line,
  );

  final field = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: line),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,

    textTheme: ThemeData(
      brightness: brightness,
    ).textTheme.apply(
      bodyColor: textColor,
      displayColor: textColor,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: field,
      enabledBorder: field,
      focusedBorder: field.copyWith(
        borderSide: BorderSide(color: accent, width: 1.6),
      ),
      labelStyle: TextStyle(color: mutedColor),
      floatingLabelStyle: TextStyle(
        color: accent,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: TextStyle(color: mutedColor),
      prefixIconColor: mutedColor,
      suffixIconColor: mutedColor,
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: on,
        disabledBackgroundColor: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black12,
        disabledForegroundColor: mutedColor,
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: on,
      shape: const StadiumBorder(),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: surfaceHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: mutedColor,
      modalBarrierColor: Colors.black.withValues(alpha: 0.7),
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: surfaceHigh,
      contentTextStyle: TextStyle(color: textColor),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),

    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: accent.withValues(alpha: 0.35),
      selectionHandleColor: accent,
    ),

    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
    ),
  );
}

// ======================= AESTHETIC ICONS =======================

IconData aestheticIcon(String id) => switch (id) {
  'grunge' => Icons.grain,
  'indie' => Icons.headphones,
  'rock_punk' => Icons.bolt,
  'soft_boy' => Icons.spa_outlined,
  'y2k' => Icons.auto_awesome,
  'dark_academia' => Icons.menu_book,
  'streetwear' => Icons.skateboarding,
  _ => Icons.checkroom,
};

// ======================= DATE FORMAT =======================

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatDate(String iso) {
  final d = DateTime.tryParse(iso);

  return d == null
      ? ''
      : '${d.day} ${_months[d.month - 1]} ${d.year}';
}

// ======================= DISPLAY NAME =======================

String displayName(String email) {
  final name = email
      .split('@')
      .first
      .split(RegExp(r'[._\-+0-9]'))
      .firstWhere(
        (part) => part.isNotEmpty,
    orElse: () => email,
  );

  return name[0].toUpperCase() + name.substring(1);
}

// ======================= GLOW BACKGROUND =======================

class GlowBackground extends StatelessWidget {
  const GlowBackground({
    super.key,
    required this.color,
    this.extra = const [],
    required this.child,
  });

  final Color color;
  final List<Color> extra;
  final Widget child;

  static const _spots = [
    Alignment(1.3, -0.2),
    Alignment(-1.2, 0.9),
    Alignment(1.1, 1.2),
  ];

  Widget _glow(
      Alignment center,
      Color c,
      double alpha,
      double radius,
      ) {
    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: radius,
              colors: [
                c.withValues(alpha: alpha),
                c.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: color),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
        builder: (context, c, child) => Stack(
          fit: StackFit.expand,
          children: [
            _glow(
              const Alignment(-1.0, -1.1),
              c ?? color,
              isDark ? 0.38 : 0.16,
              1.1,
            ),
            for (var i = 0;
            i < extra.length && i < _spots.length;
            i++)
              _glow(
                _spots[i],
                extra[i],
                isDark ? 0.2 : 0.08,
                0.9,
              ),
            child!,
          ],
        ),
        child: child,
      ),
    );
  }
}

// ======================= GLASS PANEL =======================

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    this.padding = const EdgeInsets.all(20),
    required this.child,
  });

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 24,
          sigmaY: 24,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.white.withValues(alpha: 0.85),
            borderRadius: radius,
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : AppColors.lightLine,
            ),
          ),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

// ======================= EYEBROW =======================

class Eyebrow extends StatelessWidget {
  const Eyebrow(
      this.text, {
        super.key,
        this.color,
      });

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 2.2,
        color: color ??
            (isDark
                ? Colors.white60
                : const Color(0xFF77717F)),
      ),
    );
  }
}

// ======================= STYLE PILL =======================

class StylePill extends StatelessWidget {
  const StylePill({
    super.key,
    required this.aesthetic,
    this.onTap,
    this.trailing,
  });

  final Aesthetic aesthetic;
  final VoidCallback? onTap;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    final c = Color(aesthetic.color);
    final textColor = Theme.of(context).colorScheme.onSurface;

    final shape = StadiumBorder(
      side: BorderSide(
        color: c.withValues(alpha: 0.55),
      ),
    );

    return Material(
      color: c.withValues(alpha: 0.16),
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                aestheticIcon(aesthetic.id),
                size: 16,
                color: readable(c),
              ),
              const SizedBox(width: 8),
              Text(
                aesthetic.name,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 6),
                Icon(
                  trailing,
                  size: 16,
                  color: textColor.withValues(alpha: 0.6),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ======================= ERROR BANNER =======================

class ErrorBanner extends StatelessWidget {
  const ErrorBanner(
      this.message, {
        super.key,
      });

  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: cs.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cs.error.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: cs.error,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: cs.error,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
dir -Force