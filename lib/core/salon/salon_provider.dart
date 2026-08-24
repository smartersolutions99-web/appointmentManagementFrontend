import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/providers.dart' show dioProvider;
import 'salon_config.dart';
import 'salon_repository.dart';

/// Status vezanosti aplikacije za salon.
enum SalonStatus {
  /// Još učitavamo keš (na startu) — ne znamo.
  unknown,

  /// Nema keširane konfiguracije — treba unijeti aktivacioni kod.
  notActivated,

  /// Salon je poznat (iz keša ili nakon aktivacije).
  activated,
}

/// Drži aktivnu konfiguraciju salona i njen status.
///
/// `ChangeNotifier` (isto kao `AuthController`) da bi ga GoRouter mogao lako
/// „slušati" preko `refreshListenable` i preusmjeriti na aktivacioni ekran.
class SalonConfigController extends ChangeNotifier {
  final SalonRepository _repo;

  SalonConfigController(this._repo) {
    _load();
  }

  SalonStatus _status = SalonStatus.unknown;
  SalonConfig? _config;

  SalonStatus get status => _status;
  SalonConfig? get config => _config;
  bool get isActivated => _status == SalonStatus.activated;

  /// Učitaj keširanu konfiguraciju na pokretanju aplikacije.
  Future<void> _load() async {
    final cached = await _repo.loadCached();
    _config = cached;
    _status =
        cached == null ? SalonStatus.notActivated : SalonStatus.activated;
    notifyListeners();
  }

  /// Aktivacija kodom. Vraća `null` na uspjeh ili poruku greške (za prikaz).
  Future<String?> activate(String code) async {
    try {
      _config = await _repo.activate(code);
      _status = SalonStatus.activated;
      notifyListeners();
      return null;
    } on DioException catch (e) {
      return _friendlyError(e);
    } catch (_) {
      return 'Greška pri aktivaciji. Pokušajte ponovo.';
    }
  }

  /// Osvježi konfiguraciju za već vezani salon (tiho — greške se ignorišu).
  Future<void> refresh() async {
    if (_status != SalonStatus.activated) return;
    final updated = await _repo.refresh();
    if (updated != null) {
      _config = updated;
      notifyListeners();
    }
  }

  /// Odveži aplikaciju od salona (obriši keš) — npr. „promijeni salon".
  Future<void> deactivate() async {
    await _repo.clear();
    _config = null;
    _status = SalonStatus.notActivated;
    notifyListeners();
  }

  String _friendlyError(DioException e) {
    switch (e.response?.statusCode) {
      case 404:
        return 'Aktivacioni kod nije pronađen.';
      case 410:
        return 'Aktivacioni kod je poništen.';
      default:
        return 'Greška u vezi sa serverom. Provjerite internet.';
    }
  }
}

/// Skladište konfiguracije (JSON u sigurnom skladištu).
final salonConfigStoreProvider =
    Provider<SalonConfigStore>((ref) => SalonConfigStore());

/// Repozitorijum salona (koristi zajednički Dio klijent).
final salonRepositoryProvider = Provider<SalonRepository>((ref) {
  return SalonRepository(
    ref.watch(dioProvider),
    ref.watch(salonConfigStoreProvider),
  );
});

/// Glavni provider — aktivna konfiguracija salona kroz cijelu aplikaciju.
/// Čita se svuda sa `ref.watch(salonConfigProvider)`; bez ručnog prosljeđivanja.
final salonConfigProvider =
    ChangeNotifierProvider<SalonConfigController>((ref) {
  return SalonConfigController(ref.watch(salonRepositoryProvider));
});
