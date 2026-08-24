import 'package:flutter/material.dart';

import '../../../core/responsive.dart';
import 'centered_login_layout.dart';

/// Izgled login stranice sa slikom/brendom SA STRANE (lijevo) i formom (desno).
///
/// Responzivan je SAM PO SEBI: na širokom ekranu (desktop/Windows) dijeli ekran
/// na dvije strane; na uskom (telefon) pada nazad na centrirani izgled. Tako
/// NEMA zasebnih „mobile/desktop" varijanti po salonu.
class SplitImageLoginLayout extends StatelessWidget {
  final Widget logo;
  final Widget form;

  /// Opciona pozadinska slika (URL) za lijevu stranu.
  final String? backgroundUrl;

  const SplitImageLoginLayout({
    super.key,
    required this.logo,
    required this.form,
    this.backgroundUrl,
  });

  @override
  Widget build(BuildContext context) {
    // Usko (telefon): isti izgled kao centrirani.
    if (!context.isWide) {
      return CenteredLoginLayout(logo: logo, form: form);
    }

    final theme = Theme.of(context);
    final hasBackground =
        backgroundUrl != null && backgroundUrl!.isNotEmpty;

    return Scaffold(
      body: Row(
        children: [
          // Lijeva strana — brend (boja ili pozadinska slika) sa logom.
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                image: hasBackground
                    ? DecorationImage(
                        image: NetworkImage(backgroundUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(48),
                  child: logo,
                ),
              ),
            ),
          ),

          // Desna strana — forma za prijavu.
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(48),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: form,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
