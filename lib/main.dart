import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/salon/salon_config.dart';
import 'core/salon/salon_provider.dart';
import 'core/theme.dart';
import 'router/app_router.dart';
import 'services/notification_service.dart';

/// Ulazna tačka aplikacije — odavde sve počinje.
Future<void> main() async {
  // Mora se pozvati prije asinhronih operacija prije `runApp`.
  WidgetsFlutterBinding.ensureInitialized();

  // Učitavamo podatke za formatiranje datuma (za naš jezik/format).
  await initializeDateFormatting('sr');

  // Inicijalizuj notifikacije-podsjetnike (na webu/desktopu je ovo no-op).
  await notificationService.init();

  // `ProviderScope` je „korijen“ za Riverpod — bez njega provideri ne rade.
  runApp(const ProviderScope(child: SalonApp()));
}

/// Glavni widget aplikacije.
class SalonApp extends ConsumerWidget {
  const SalonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dohvatamo router (zna sve ekrane i pravila navigacije).
    final router = ref.watch(routerProvider);

    // Tema se gradi iz brenda aktivnog salona. Dok salon nije aktiviran
    // (aktivacioni ekran), koristimo neutralni brend.
    final salon = ref.watch(salonConfigProvider).config;
    final brand = salon?.brand ?? kNeutralBrand;
    final theme = buildSalonTheme(brand);

    return MaterialApp.router(
      title: salon?.name ?? 'Salon Menadžment',
      debugShowCheckedModeBanner: false,

      // Tema (svjetlina dolazi iz brenda salona). Oba slota su ista da
      // podešavanje uređaja ne bi mijenjalo izabranu svjetlinu.
      theme: theme,
      darkTheme: theme,
      themeMode: brand.brightnessValue == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,

      // Povezujemo GoRouter sa aplikacijom.
      routerConfig: router,

      // Iza CIJELE aplikacije crtamo tamnu podlogu (Scaffold-i su prozirni u
      // temi). Logo-watermark NIJE ovdje — crta se u AppShell-u, centriran u
      // prostoru sadržaja, pa se NE pojavljuje na login stranici.
      builder: (context, child) =>
          _AppBackground(child: child ?? const SizedBox.shrink()),
    );
  }
}

/// Tamna podloga cijele aplikacije (jednobojna).
///
/// Scaffold-i su prozirni (vidi theme.dart), pa se ova boja vidi na svim
/// ekranima. Logo-watermark se crta zasebno u AppShell-u (samo za stranice
/// UNUTAR aplikacije), pa login stranica ostaje bez watermarka.
class _AppBackground extends StatelessWidget {
  final Widget child;
  const _AppBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: child,
    );
  }
}
