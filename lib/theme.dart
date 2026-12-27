import 'package:flutter/material.dart';

/// GA-RTR brand: navy wordmark with the blue -> violet gradient from his logo.
class GaColors {
  static const blue = Color(0xFF2F63E8);
  static const violet = Color(0xFF7B4DFF);
  static const cyan = Color(0xFF1FB6DA);
  static const navy = Color(0xFF101B33);
  static const gradient = LinearGradient(
    colors: [blue, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const lightBg = Color(0xFFF5F7FC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceAlt = Color(0xFFF2F6FD);
  static const lightLine = Color(0xFFE1E8F3);
  static const lightText = Color(0xFF101B33);
  static const lightMuted = Color(0xFF66748D);

  static const darkBg = Color(0xFF080C14);
  static const darkSurface = Color(0xFF111927);
  static const darkSurfaceAlt = Color(0xFF16202F);
  static const darkLine = Color(0xFF1E293B);
  static const darkText = Color(0xFFEAF1FF);
  static const darkMuted = Color(0xFF8FA0B8);

  static const success = Color(0xFF2FBF7E);
  static const danger = Color(0xFFE2574C);
  static const warn = Color(0xFFD89A44);
}

class GaTheme {
  static ThemeData build(bool dark) {
    final bg = dark ? GaColors.darkBg : GaColors.lightBg;
    final surface = dark ? GaColors.darkSurface : GaColors.lightSurface;
    final text = dark ? GaColors.darkText : GaColors.lightText;
    final muted = dark ? GaColors.darkMuted : GaColors.lightMuted;
    final line = dark ? GaColors.darkLine : GaColors.lightLine;
    final base = dark ? ThemeData.dark() : ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      colorScheme: base.colorScheme.copyWith(
        primary: GaColors.blue,
        secondary: GaColors.violet,
        surface: surface,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: text,
        displayColor: text,
        fontFamily: 'Roboto',
      ),
      dividerColor: line,
      pageTransitionsTheme: GaPageTransitions.theme,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark ? GaColors.darkSurfaceAlt : GaColors.lightText,
        contentTextStyle: TextStyle(color: dark ? GaColors.darkText : Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? GaColors.darkSurfaceAlt : GaColors.lightSurfaceAlt,
        hintStyle: TextStyle(color: muted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: GaColors.blue, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: GaColors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  static const cardRadius = 22.0;
}

/// One transition for every platform.
///
/// The default Cupertino/Material builders slide the new route in from the
/// leading edge (the left edge in Arabic RTL) while the previous route stays
/// painted behind it. On the web build a captured frame of that slide shows two
/// screens side by side, which reads as a drawing fault. A fade with a small
/// vertical lift never puts two routes next to each other, on any platform.
class GaPageTransitions extends PageTransitionsBuilder {
  const GaPageTransitions();

  static const PageTransitionsTheme theme = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: GaPageTransitions(),
      TargetPlatform.iOS: GaPageTransitions(),
      TargetPlatform.linux: GaPageTransitions(),
      TargetPlatform.macOS: GaPageTransitions(),
      TargetPlatform.windows: GaPageTransitions(),
      TargetPlatform.fuchsia: GaPageTransitions(),
    },
  );

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
