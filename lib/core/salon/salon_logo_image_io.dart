import 'dart:io';

import 'package:flutter/material.dart';

const _fallbackAsset = 'assets/logo/logo.png';

/// Desktop / mobilne platforme: prvo keširani fajl, pa mreža, pa bundlovani logo.
Widget salonLogoImage(
  String? cachePath,
  String? url, {
  double? width,
  BoxFit fit = BoxFit.contain,
}) {
  if (cachePath != null && File(cachePath).existsSync()) {
    return Image.file(File(cachePath), width: width, fit: fit);
  }
  if (url != null && url.isNotEmpty) {
    return Image.network(
      url,
      width: width,
      fit: fit,
      errorBuilder: (_, __, ___) =>
          Image.asset(_fallbackAsset, width: width, fit: fit),
    );
  }
  return Image.asset(_fallbackAsset, width: width, fit: fit);
}
