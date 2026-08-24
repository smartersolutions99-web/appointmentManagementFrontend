import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config.dart';
import 'salon_config.dart';
import 'salon_logo_cache.dart';

/// Lokalno čuvanje konfiguracije salona (JSON) — radi na SVIM platformama
/// (uključujući web), jer `flutter_secure_storage` ima i web implementaciju.
class SalonConfigStore {
  static const _key = 'salon_config_json';

  final FlutterSecureStorage _storage;
  SalonConfigStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> save(SalonConfig config) async {
    await _storage.write(key: _key, value: jsonEncode(config.toJson()));
  }

  Future<SalonConfig?> load() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return SalonConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Neispravan/zastario keš — ponašaj se kao da salon nije aktiviran.
      return null;
    }
  }

  Future<void> clear() => _storage.delete(key: _key);
}

/// Sva mrežna + keš logika oko konfiguracije salona.
///
/// - [activate]: razmijeni aktivacioni kod za konfiguraciju (javni endpoint).
/// - [loadCached]: pročitaj keširanu konfiguraciju (ili null na prvom pokretanju).
/// - [refresh]: ponovo povuci konfiguraciju za vezani salon (nakon prijave /
///   povratka u aplikaciju) da izmjene iz backoffice-a stignu do aplikacije.
/// - [clear]: obriši keš (npr. „promijeni salon").
class SalonRepository {
  final Dio _dio;
  final SalonConfigStore _store;

  SalonRepository(this._dio, this._store);

  Future<SalonConfig> activate(String code) async {
    final res = await _dio.post<dynamic>(
      '/api/activation/redeem',
      data: {
        'code': code.trim(),
        'deviceLabel': AppConfig.deviceLabel,
      },
    );
    final config = SalonConfig.fromJson(_asMap(res.data));
    final cached = await _cacheAssets(config);
    await _store.save(cached);
    return cached;
  }

  Future<SalonConfig?> loadCached() => _store.load();

  Future<SalonConfig?> refresh() async {
    try {
      final res = await _dio.get<dynamic>('/api/salon/config');
      final config = SalonConfig.fromJson(_asMap(res.data));
      final cached = await _cacheAssets(config);
      await _store.save(cached);
      return cached;
    } catch (_) {
      // Mreža/token problem — zadrži postojeći keš.
      return null;
    }
  }

  Future<void> clear() => _store.clear();

  /// Preuzmi i keširaj logo (gdje je moguće) i vrati konfiguraciju sa
  /// popunjenom lokalnom putanjom. Na web-u putanja ostaje null (koristi se
  /// mrežni logo).
  Future<SalonConfig> _cacheAssets(SalonConfig config) async {
    final url = config.logoUrl;
    if (url == null || url.isEmpty) return config;
    final path = await cacheSalonLogo(_dio, url, 'logo_${config.id}.img');
    return config.copyWith(logoCachePath: path);
  }

  Map<String, dynamic> _asMap(dynamic data) => data is Map<String, dynamic>
      ? data
      : Map<String, dynamic>.from(data as Map);
}
