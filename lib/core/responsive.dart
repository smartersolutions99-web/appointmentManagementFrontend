import 'package:flutter/widgets.dart';

/// Jedno mjesto za „prelomne tačke" (breakpoints) responzivnog rasporeda.
///
/// Do sada su vrijednosti (800/600/560) bile raštrkane kao goli brojevi po
/// ekranima. Ovdje ih objedinjujemo da bi bile dosljedne i lako izmjenjive.
class Breakpoints {
  Breakpoints._();

  /// Iznad ove širine tretiramo ekran kao „široki" (desktop / Windows / tablet
  /// položen) — npr. NavigationRail umjesto Drawer-a.
  static const double wide = 800;

  /// Granica za kompaktne (uske telefonske) rasporede.
  static const double compact = 600;
}

/// Kratke pomoćne metode nad `BuildContext` za responzivnost.
extension ResponsiveX on BuildContext {
  /// Trenutna širina ekrana u logičkim pikselima.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Da li je ekran „širok" (vidi [Breakpoints.wide]).
  bool get isWide => screenWidth >= Breakpoints.wide;

  /// Da li je ekran kompaktan (uzak telefon).
  bool get isCompact => screenWidth < Breakpoints.compact;
}
