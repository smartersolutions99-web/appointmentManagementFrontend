import 'package:flutter/material.dart';

import 'salon/salon_config.dart';

/// Gradi temu (Material 3) iz „tokena" brenda jednog salona.
///
/// Cijela aplikacija je jedna, a izgled se razlikuje po salonu. Zato temu NE
/// pišemo ručno po salonu, nego je GRADIMO iz [SalonBrand] (boja, svjetlina,
/// zaobljenost, font). Iz jedne „sjemenske" boje Flutter pravi usklađenu paletu.
ThemeData buildSalonTheme(SalonBrand brand) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: brand.seed,
    brightness: brand.brightnessValue,
  );
  final radius = brand.borderRadius;

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,

    // Font brenda (null = podrazumijevani sistemski font).
    fontFamily: brand.fontFamily,

    // Pozadinu Scaffold-a činimo PROZIRNOM da bi se korijenska podloga (i
    // logo-watermark iz AppShell-a) vidjeli kroz SVE ekrane. Stvarnu boju crta
    // korijenski `builder` u main.dart.
    scaffoldBackgroundColor: Colors.transparent,

    // Zaobljena polja za unos teksta.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),

    // Zaobljena, „prozračna" dugmad.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    ),

    appBarTheme: const AppBarTheme(centerTitle: false),
  );
}

/// Zadržano radi kompatibilnosti dok se sve ne prebaci na [buildSalonTheme].
///
/// Ranije je aplikacija imala fiksnu temu. Sada je tema po salonu, ali dok
/// `main.dart` ne dobije brend iz `salonConfigProvider`-a, koristimo neutralnu.
class AppTheme {
  AppTheme._();

  /// Neutralna svijetla tema (prije aktivacije / rezervno).
  static ThemeData light() =>
      buildSalonTheme(kNeutralBrand.copyWith(brightness: 'light'));

  /// Neutralna tamna tema (prije aktivacije / rezervno).
  static ThemeData dark() => buildSalonTheme(kNeutralBrand);
}
