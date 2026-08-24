// Keširanje logotipa salona na disk — da login stranica prikaže logo i offline.
//
// Uslovni import (isti obrazac kao `shared/file_download.dart`): na web-u nema
// fajl-sistema pa se koristi „web" verzija koja vraća null (tada UI koristi
// mrežni logo), a na ostalim platformama prava „io" verzija koja piše fajl.
export 'salon_logo_cache_io.dart'
    if (dart.library.html) 'salon_logo_cache_web.dart';
