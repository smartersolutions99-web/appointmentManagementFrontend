import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

// Generator upisuje dopunjeni kod u ove fajlove: dart run build_runner build
part 'salon_config.freezed.dart';
part 'salon_config.g.dart';

/// Konfiguracija JEDNOG salona (brend + dozvoljene funkcije).
///
/// Ovo NE dolazi iz koda nego sa servera — aplikacija je jedna za sve salone,
/// a server (preko aktivacionog koda) vraća baš ovaj JSON. Zato je model
/// `fromJson`-serijabilan, a boje/izgled čuvamo kao proste vrijednosti (hex,
/// stringovi) koje kasnije pretvaramo u Flutter tipove (vidi ekstenzije dole).
@freezed
class SalonConfig with _$SalonConfig {
  const factory SalonConfig({
    required String id,
    required String name,

    /// Vizuelni „tokeni" brenda (boja, zaobljenost, font, izgled login-a).
    required SalonBrand brand,

    /// Ključevi funkcija koje su UKLJUČENE za ovaj salon (npr. "inventory").
    @Default(<String>[]) List<String> features,

    /// Udaljena adresa logotipa (server je servira javno).
    String? logoUrl,

    /// Lokalna putanja keširanog logotipa (popuni se nakon preuzimanja) —
    /// da login stranica prikaže logo i kad nema interneta.
    String? logoCachePath,
  }) = _SalonConfig;

  factory SalonConfig.fromJson(Map<String, dynamic> json) =>
      _$SalonConfigFromJson(json);
}

/// Vizuelni tokeni brenda. Iz njih se GRADI tema (vidi `buildSalonTheme`).
@freezed
class SalonBrand with _$SalonBrand {
  const factory SalonBrand({
    /// Osnovna („seed") boja u hex obliku, npr. "#6750A4".
    required String seedColor,

    /// "dark" ili "light" — svjetlina teme.
    @Default('dark') String brightness,

    /// Zaobljenost ivica (polja, dugmad, kartice).
    @Default(12) double borderRadius,

    /// Ime fonta (null = podrazumijevani sistemski font).
    String? fontFamily,

    /// Izgled login stranice: "centered" ili "splitImage".
    @Default('centered') String loginLayout,

    /// Opciona pozadinska slika za login (koristi je "splitImage").
    String? loginBackgroundUrl,
  }) = _SalonBrand;

  factory SalonBrand.fromJson(Map<String, dynamic> json) =>
      _$SalonBrandFromJson(json);
}

/// Neutralni brend — koristi se PRIJE aktivacije (na aktivacionom ekranu),
/// dok aplikacija još ne zna koji je salon.
const SalonBrand kNeutralBrand = SalonBrand(seedColor: '#6750A4');

/// Pomoćne metode nad `SalonConfig`.
extension SalonConfigX on SalonConfig {
  /// Da li je funkcija (feature) uključena za ovaj salon.
  bool has(String feature) => features.contains(feature);
}

/// Pretvaranje prostih vrijednosti brenda u Flutter tipove.
extension SalonBrandX on SalonBrand {
  /// Hex string ("#RRGGBB") → `Color`. Otporno na mala/velika slova i "#".
  Color get seed {
    final hex = seedColor.replaceFirst('#', '').trim();
    return Color(int.parse('FF$hex', radix: 16));
  }

  /// "light" → svijetla tema; sve ostalo → tamna (podrazumijevano).
  Brightness get brightnessValue =>
      brightness == 'light' ? Brightness.light : Brightness.dark;

  /// Da li login koristi izgled sa slikom sa strane.
  bool get isSplitImageLogin => loginLayout == 'splitImage';
}
