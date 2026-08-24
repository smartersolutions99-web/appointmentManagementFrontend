import 'package:flutter/material.dart';

/// Klasičan, centriran izgled login stranice (logo na vrhu, forma ispod).
///
/// Ovo je podrazumijevani izgled i lijepo radi i na telefonu i na desktopu
/// (širina forme je ograničena). Prima gotove „slotove" — [logo] i [form] —
/// pa ne zna ništa o logici prijave.
class CenteredLoginLayout extends StatelessWidget {
  final Widget logo;
  final Widget form;

  const CenteredLoginLayout({
    super.key,
    required this.logo,
    required this.form,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: logo),
                const SizedBox(height: 24),
                form,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
