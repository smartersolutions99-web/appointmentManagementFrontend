// Widget koji prikazuje logo salona, biran po dostupnosti:
//   1) keširani fajl na disku (offline, samo ne-web),
//   2) mrežni logo (logoUrl),
//   3) bundlovani rezervni logo (assets/logo/logo.png).
//
// Uslovni import: web verzija ne dira `dart:io` (nema fajl-sistema).
export 'salon_logo_image_io.dart'
    if (dart.library.html) 'salon_logo_image_web.dart';
