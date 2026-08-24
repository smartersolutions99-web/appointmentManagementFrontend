import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/config.dart';
import '../core/salon/salon_config.dart';
import '../core/salon/salon_logo_image.dart';
import '../core/salon/salon_provider.dart';
import '../features/appointments/reminders.dart';
import '../features/update/update_gate.dart';
import '../services/providers.dart';
import '../services/update_service.dart';
import 'app_router.dart';

/// Jedna stavka u meniju.
class _NavItem {
  final String route;
  final IconData icon;
  final String label;
  final bool adminOnly; // Da li je vidljiva samo administratoru.

  /// Ako je zadato, stavka se vidi SAMO ako salon ima uključenu tu funkciju
  /// (feature flag sa servera). Ako je null → stavka je „osnovna" i uvijek se
  /// vidi (uz eventualno ograničenje po ulozi [adminOnly]).
  final String? feature;

  const _NavItem(this.route, this.icon, this.label,
      {this.adminOnly = false, this.feature});
}

/// Sve stavke menija. Redoslijed = redoslijed u meniju.
const _allItems = <_NavItem>[
  _NavItem(Routes.dashboard, Icons.dashboard_outlined, 'Početna'),
  _NavItem(Routes.appointments, Icons.event_outlined, 'Termini'),
  _NavItem(Routes.customers, Icons.people_outline, 'Klijenti'),
  // „Preparati" objedinjuje: Nabavka, Proizvodi, Prodaja, Dobavljači (+ Stanje).
  _NavItem(Routes.preparati, Icons.inventory_2_outlined, 'Preparati',
      feature: 'inventory'),
  _NavItem(Routes.employees, Icons.badge_outlined, 'Zaposleni', adminOnly: true),
  _NavItem(Routes.services, Icons.content_cut, 'Usluge', adminOnly: true),
  // Radno vrijeme, Šabloni smjena i Dodjela smjena: zaposleni ih vidi u režimu
  // „samo pregled" (bez izmjena) — zato NISU više adminOnly.
  _NavItem(Routes.workingHours, Icons.access_time, 'Radno vrijeme',
      feature: 'workingHours'),
  _NavItem(Routes.shiftTemplates, Icons.calendar_view_week, 'Šabloni smjena',
      feature: 'shiftTemplates'),
  _NavItem(Routes.shiftAssignments, Icons.assignment_ind_outlined,
      'Dodjela smjena',
      feature: 'assignments'),
  _NavItem(Routes.suspicious, Icons.report_gmailerrorred_outlined,
      'Sumnjivi termini',
      adminOnly: true),
  _NavItem(Routes.reports, Icons.bar_chart_outlined, 'Izvještaji',
      adminOnly: true, feature: 'reports'),
  // „Bakšiš" vidi svako (zaposleni vidi/unosi samo svoje — backend to čuva).
  _NavItem(Routes.tips, Icons.savings_outlined, 'Bakšiš'),
];

/// Da li je bočni meni proširen (ikonice + tekst) ili skupljen (samo ikonice).
/// Čuvamo ga u provideru da izbor ostane zapamćen dok se krećemo kroz ekrane.
final railExtendedProvider = StateProvider<bool>((ref) => true);

/// Verzija aplikacije (npr. "1.2.0") — čita se iz same aplikacije i prikazuje
/// pored naslova (lako se vidi koja je verzija instalirana).
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.version;
});

/// Provjera nadogradnje. Riverpod pokreće ovo JEDNOM i kešira rezultat, pa je
/// otporno na ponovno građenje widgeta (za razliku od okidača u `initState`).
final updateCheckProvider = FutureProvider<UpdateInfo?>((ref) async {
  return checkForUpdate();
});

/// Da se dijalog nadogradnje prikaže samo jednom po pokretanju aplikacije.
bool _updateDialogShown = false;

/// Zajednički „okvir“ oko svih glavnih ekrana: bočni meni + naslovna traka.
///
/// Na širokim ekranima prikazuje bočnu traku (NavigationRail), a na uskim
/// (telefon) koristi „hamburger“ meni (Drawer). Tako je prilagodljiv.
class AppShell extends ConsumerWidget {
  final Widget child; // Trenutni ekran (mijenja ga GoRouter).

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final salon = ref.watch(salonConfigProvider).config;

    // Da li je stavka dozvoljena po feature-flag-u salona.
    // Operater (SUPER_SUPER_ADMIN) uvijek vidi sve — da može da administrira
    // bilo koji salon koji impersonira.
    bool featureAllowed(_NavItem item) {
      if (item.feature == null) return true;
      if (auth.isSuperSuperAdmin) return true;
      return salon?.has(item.feature!) ?? true;
    }

    // Filtriramo meni prema ulozi (role-based) I prema funkcijama salona.
    final items = _allItems
        .where((item) =>
            (!item.adminOnly || auth.isAdmin) && featureAllowed(item))
        .toList();

    // Pronađi koja je stavka trenutno aktivna (na osnovu putanje u URL-u).
    final location = GoRouterState.of(context).matchedLocation;
    var selectedIndex = items.indexWhere((i) => i.route == location);
    if (selectedIndex < 0) selectedIndex = 0;

    final currentTitle = items[selectedIndex].label;

    // Uz naslov pokaži i verziju aplikacije (npr. „Početna · v1.2.0").
    final version = ref.watch(appVersionProvider).value ?? '';
    final titleText =
        version.isEmpty ? currentTitle : '$currentTitle  ·  v$version';

    // Nadogradnja: kad provjera stigne i ima novije verzije, prikaži dijalog
    // (samo jednom po pokretanju). Pošto ovo prati provider, radi bez obzira
    // na to koliko se puta AppShell pregradi nakon prijave.
    final updateInfo = ref.watch(updateCheckProvider).value;
    if (updateInfo != null && !_updateDialogShown) {
      _updateDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showUpdateDialog(context, updateInfo);
      });
    }

    // Široki ekran (tablet/desktop) → bočna traka. Uski (telefon) → drawer.
    final isWide = MediaQuery.sizeOf(context).width >= 800;

    void onSelect(int index) {
      context.go(items[index].route);
      // Na uskom ekranu zatvori drawer nakon izbora.
      if (!isWide) Navigator.of(context).maybePop();
    }

    final logoutButton = IconButton(
      tooltip: 'Odjavi se',
      icon: const Icon(Icons.logout),
      onPressed: () => ref.read(authControllerProvider).logout(),
    );

    // Ručna provjera ažuriranja — pouzdano dugme (za slučaj da se automatska
    // provjera pri prijavi ne pokrene, npr. kad OS drži aplikaciju u pozadini).
    final updateCheckButton = IconButton(
      tooltip: 'Provjeri ažuriranje',
      icon: const Icon(Icons.system_update),
      onPressed: () => _showUpdateCheck(context),
    );

    // ⭳ dugme prikazujemo SAMO u TEST (dev) buildu — u produkciji app bar
    // ostaje čist (kao i crvena TEST traka, koja je isto vezana za isDev).
    final appBarActions = <Widget>[
      if (AppConfig.isDev) updateCheckButton,
      logoutButton,
    ];

    // Sadržaj + blijedi logo (watermark) IZA njega. Pošto je ovo `body` unutar
    // AppShell-a (desno od bočnog menija, ispod app bara), watermark se centrira
    // u DOSTUPNOM prostoru sadržaja — a ne preko cijelog ekrana.
    // U „support modu" (SUPER_SUPER_ADMIN impersonira salon) iznad sadržaja
    // stoji jasno obojen baner sa nazivom salona i akcijama.
    Widget mainBody = Stack(
      children: [
        const Positioned.fill(child: IgnorePointer(child: _WatermarkLogo())),
        RemindersController(child: child),
      ],
    );
    if (auth.impersonating) {
      mainBody = Column(
        children: [const _SupportBanner(), Expanded(child: mainBody)],
      );
    }
    // TEST okruženje (dev build) → jasna crvena traka na samom vrhu, da se
    // test aplikacija nikad ne pobrka sa produkcijom.
    if (AppConfig.isDev) {
      mainBody = Column(
        children: [const _TestBanner(), Expanded(child: mainBody)],
      );
    }

    if (isWide) {
      // Da li je bočna traka trenutno proširena (tekst uz ikonice).
      final isExtended = ref.watch(railExtendedProvider);

      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: isExtended,
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelect,
              // Vrh trake: logo + dugme za skupljanje/proširenje menija.
              leading: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Icon(Icons.cut, size: 32),
                  ),
                  IconButton(
                    tooltip: isExtended ? 'Skupi meni' : 'Proširi meni',
                    icon: Icon(isExtended ? Icons.menu_open : Icons.menu),
                    onPressed: () => ref
                        .read(railExtendedProvider.notifier)
                        .state = !isExtended,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              destinations: [
                for (final item in items)
                  NavigationRailDestination(
                    // Kad je traka skupljena, vidi se samo ikonica — pa na hover
                    // preko ikonice pokazujemo tooltip sa nazivom stavke.
                    // Kad je proširena, naziv već stoji pored, pa tooltip ne treba.
                    icon: isExtended
                        ? Icon(item.icon)
                        : Tooltip(
                            message: item.label,
                            child: Icon(item.icon),
                          ),
                    label: Text(item.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Scaffold(
                appBar: AppBar(
                  title: Text(titleText),
                  actions: appBarActions,
                ),
                body: mainBody,
              ),
            ),
          ],
        ),
      );
    }

    // Uski ekran (telefon).
    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
        actions: appBarActions,
      ),
      drawer: NavigationDrawer(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelect,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 16, 12),
            child: Text(salon?.name ?? 'Salon Menadžment',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          for (final item in items)
            NavigationDrawerDestination(
              icon: Icon(item.icon),
              label: Text(item.label),
            ),
        ],
      ),
      body: mainBody,
    );
  }
}

/// Ručna provjera ažuriranja (dugme u gornjoj traci).
///
/// Prozor iskoči ODMAH i vrti spinner dok provjera (sa timeout-om) ne završi:
///  - ima nadogradnje  → dugme „Ažuriraj sada" pokreće standardni tok,
///  - nema / greška     → u TEST buildu ispiše punu dijagnostiku (tačan razlog),
///                        u produkciji samo poruku „Imate najnoviju verziju".
/// Dugmad su `TextButton` (ne `FilledButton`) zbog globalne teme dugmadi.
void _showUpdateCheck(BuildContext context) {
  showDialog<void>(
    context: context,
    useRootNavigator: true,
    builder: (ctx) => AlertDialog(
      title: const Text('Provjera ažuriranja'),
      content: FutureBuilder<UpdateInfo?>(
        future: checkForUpdate(),
        builder: (c, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 90,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final info = snap.data;
          if (info != null) {
            // Ima nadogradnje → ponudi „Ažuriraj sada".
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dostupna je nova verzija ${info.latestVersion}.'),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      showUpdateDialog(context, info);
                    },
                    child: const Text('Ažuriraj sada'),
                  ),
                ),
              ],
            );
          }
          // Nema nadogradnje (ili greška).
          if (AppConfig.isDev) {
            // TEST build → puna dijagnostika (zašto nema prompta).
            return FutureBuilder<String>(
              future: updateDiagnosticReport(),
              builder: (c2, s2) {
                if (s2.connectionState != ConnectionState.done) {
                  return const SizedBox(
                    height: 90,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return SingleChildScrollView(
                  child: SelectableText(s2.data ?? 'nema podataka'),
                );
              },
            );
          }
          return const Text('Imate najnoviju verziju.');
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Zatvori'),
        ),
      ],
    ),
  );
}

/// Blijedi logo (watermark) koji stoji IZA sadržaja stranica.
///
/// Centriran je u prostoru u kojem se nalazi — u AppShell-u to je oblast
/// SADRŽAJA (desno od bočnog menija, ispod app bara), pa djeluje uravnoteženo
/// bez obzira na meni i eventualne header/footer trake.
class _WatermarkLogo extends ConsumerWidget {
  const _WatermarkLogo();

  /// Vidljivost (0.0–1.0). Veći broj = jače vidljiv logo.
  /// Podesi po ukusu: 0.06 = jedva vidljiv, 0.18 = izraženiji.
  static const double _opacity = 0.12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watermark koristi logo aktivnog salona (keš → mreža → rezervni).
    final salon = ref.watch(salonConfigProvider).config;
    return Center(
      child: FractionallySizedBox(
        widthFactor: 0.55, // 55% širine dostupnog prostora
        child: Opacity(
          opacity: _opacity,
          child: salonLogoImage(
            salon?.logoCachePath,
            salon?.logoUrl,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

/// Crvena traka koja se vidi SAMO u TEST (dev) buildu.
///
/// Svrha: da na prvi pogled znaš da radiš u test aplikaciji (dev backend,
/// zasebna baza) — a ne u produkciji sa pravim podacima salona.
class _TestBanner extends StatelessWidget {
  const _TestBanner();

  /// Dodir na traku → prozor iskoči ODMAH (dokaz da dodir radi), pa unutra
  /// vrti spinner dok svježa provjera ne završi (ima timeout, ne visi vječno).
  /// (Privremena dijagnostika dok tražimo zašto se update ne pojavljuje.)
  void _showDiagnostics(BuildContext context) {
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => AlertDialog(
        title: const Text('Dijagnostika nadogradnje'),
        content: FutureBuilder<String>(
          future: updateDiagnosticReport(),
          builder: (c, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 90,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return SingleChildScrollView(
              child: SelectableText(snap.data ?? 'nema podataka'),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Zatvori'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.red.shade700,
      child: InkWell(
        onTap: () => _showDiagnostics(context),
        child: const SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.science_outlined, size: 16, color: Colors.white),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'TEST — dodirni za dijagnostiku nadogradnje',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Baner „support moda" (SUPER_SUPER_ADMIN impersonira salon) — jasno drugačija
/// boja + naziv salona i akcije „Promijeni salon" / „Izađi".
class _SupportBanner extends ConsumerWidget {
  const _SupportBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final theme = Theme.of(context);
    final fg = theme.colorScheme.onTertiary;
    final where = [
      if ((auth.supportBusinessName ?? '').isNotEmpty)
        auth.supportBusinessName!,
      if ((auth.supportSellingPlaceName ?? '').isNotEmpty)
        auth.supportSellingPlaceName!,
    ].join(' › ');

    return Material(
      color: theme.colorScheme.tertiary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: Row(
            children: [
              Icon(Icons.build_circle, size: 18, color: fg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '🛠️ Podrška — ${where.isEmpty ? 'salon' : where}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: fg, fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: () => context.go(Routes.support),
                style: TextButton.styleFrom(foregroundColor: fg),
                child: const Text('Promijeni salon'),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(authControllerProvider).exitImpersonation(),
                style: TextButton.styleFrom(foregroundColor: fg),
                child: const Text('Izađi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
