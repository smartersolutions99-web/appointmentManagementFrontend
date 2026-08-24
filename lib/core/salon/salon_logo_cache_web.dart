import 'package:dio/dio.dart';

/// Web: nema lokalnog fajl-sistema za keširanje, pa vraćamo `null`. UI tada
/// prikazuje logo direktno sa mreže (`Image.network(logoUrl)`), što je na web-u
/// sasvim u redu (web je ionako uvijek „online").
Future<String?> cacheSalonLogo(Dio dio, String url, String filename) async =>
    null;
