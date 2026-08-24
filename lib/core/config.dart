import 'package:flutter/foundation.dart' show kIsWeb;

/// Globalna podešavanja aplikacije.
///
/// Ovdje se nalazi adresa servera. Promijeni je prema svom okruženju
/// (vidi KOMANDE_I_TUTORIJAL.md, sekcija 6).
class AppConfig {
  AppConfig._(); // Privatni konstruktor — klasa se koristi samo statički.

  // ==========================================================================
  //  OKRUŽENJE (produkcija vs. test)
  // --------------------------------------------------------------------------
  //  Okruženje se bira PRI GRAĐENJU aplikacije, preko `--dart-define`:
  //
  //     Produkcija:  flutter build ... --dart-define=APP_ENV=prod
  //     Test:        flutter build ... --dart-define=APP_ENV=dev
  //
  //  Ako se NIŠTA ne navede, podrazumijeva se 'prod' — tako obična produkcijska
  //  komanda radi kao i do sada. Ovo je namjerno: nikad slučajno ne objaviš
  //  test build. (Ranije se backend biralo ručnim komentarisanjem koda ispod,
  //  što je bilo lako pokvariti — sada je nemoguće zamijeniti okruženja.)
  // ==========================================================================

  /// Naziv okruženja iz build-komande ('prod' ili 'dev'). Podrazumijevano 'prod'.
  static const String _env =
      String.fromEnvironment('APP_ENV', defaultValue: 'prod');

  /// `true` ako je ovo TEST (development) build. Koristi se da:
  ///  - se gađa dev backend (zasebna baza),
  ///  - se ISKLJUČI provjera nadogradnje (test ne smije da tjera na prod),
  ///  - se prikaže crvena „TEST" traka u aplikaciji.
  static bool get isDev => _env == 'dev';

  /// Produkcijski backend (Railway) — prava baza pravih salona.
  static const String _prodUrl =
      'https://appointmentmanagement-production-543b.up.railway.app';

  /// Development (test) backend (Railway) — ZASEBNA baza, samo za testiranje.
  static const String _devUrl =
      'https://appointmentmanagement-development.up.railway.app';

  /// Puna Railway adresa za trenutno okruženje (desktop / Android / iOS).
  static String get _railwayUrl => isDev ? _devUrl : _prodUrl;

  /// Osnovna adresa backend servera.
  ///
  /// - Desktop / Android / iOS: puna Railway adresa (prod ili dev, vidi gore).
  /// - Web (Vercel): koristi ISTI domen kao sajt (npr. https://tvoj-app.vercel.app),
  ///   pa pozivi idu na `/api/...` na tom domenu, a Vercel ih proksira na Railway
  ///   (vidi `vercel.json` u korijenu projekta). Time browser vidi „isti domen"
  ///   pa NEMA CORS problema — bez ikakvih izmjena backenda.
  ///
  /// Napomena za lokalni web-dev (`flutter run -d chrome`): tu nema Vercel
  /// proksija, pa web-dev radi samo ako backend dozvoli CORS ili ako testiraš
  /// već deployovanu verziju. Za razvoj koristi desktop (`flutter run -d windows`).
  static String get baseUrl => kIsWeb ? Uri.base.origin : _railwayUrl;

  /// Naziv ovog uređaja koji šaljemo serveru pri prijavi (za upravljanje sesijama).
  static const String deviceLabel = 'Flutter aplikacija';

  /// Podrazumijevana veličina stranice za paginaciju (klijenti, termini).
  static const int defaultPageSize = 20;

  /// Osnovna adresa repozitorijuma sa izdanjima (version.json + instalacioni fajlovi).
  static const String _releasesBase =
      'https://raw.githubusercontent.com/smartersolutions99-web/AppointmentManagementApps/main';

  /// Adresa JSON manifesta za provjeru nadogradnje.
  ///
  /// DVA ODVOJENA KANALA — da test i produkcija imaju NEZAVISAN auto-update:
  ///  - Produkcija → `version.json`        (produkcijski APK/EXE),
  ///  - Test (dev) → `version-test.json`   (TEST APK/EXE).
  /// Tako test app nudi/instalira samo NOVE test verzije, nikad produkciju
  /// (i obrnuto) — iako oba stoje na istom uređaju.
  ///
  /// Manifest mora biti oblika:
  /// {
  ///   "android": { "latestVersion": "1.1.0", "minVersion": "1.0.0", "url": "https://.../salon-1.1.0.apk" },
  ///   "windows": { "latestVersion": "1.1.0", "minVersion": "1.0.0", "url": "https://.../salon-setup-1.1.0.exe" },
  ///   "notes": "Šta je novo u ovoj verziji."
  /// }
  static String get updateManifestUrl => isDev
      ? '$_releasesBase/version-test.json'
      : '$_releasesBase/version.json';
}
