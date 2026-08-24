import 'package:flutter/material.dart';

const _fallbackAsset = 'assets/logo/logo.png';

/// Web: nema keširanog fajla — koristi mrežni logo, pa bundlovani rezervni.
Widget salonLogoImage(
  String? cachePath,
  String? url, {
  double? width,
  BoxFit fit = BoxFit.contain,
}) {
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
