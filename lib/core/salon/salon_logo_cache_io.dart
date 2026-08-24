import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// Desktop / mobilne platforme: preuzmi logo sa [url] i sačuvaj ga u folder
/// dokumenata aplikacije (podfolder `salon/`). Vraća putanju do sačuvanog fajla
/// ili `null` ako preuzimanje ne uspije (tada UI pada nazad na mrežni logo).
Future<String?> cacheSalonLogo(Dio dio, String url, String filename) async {
  try {
    final res = await dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = res.data;
    if (bytes == null || bytes.isEmpty) return null;

    final dir = await getApplicationDocumentsDirectory();
    final salonDir =
        Directory('${dir.path}${Platform.pathSeparator}salon');
    if (!salonDir.existsSync()) {
      salonDir.createSync(recursive: true);
    }

    final file =
        File('${salonDir.path}${Platform.pathSeparator}$filename');
    await file.writeAsBytes(bytes);
    return file.path;
  } catch (_) {
    return null;
  }
}
