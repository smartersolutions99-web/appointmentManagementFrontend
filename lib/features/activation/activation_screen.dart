import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/salon/salon_provider.dart';
import '../../shared/widgets.dart';

/// Ekran za AKTIVACIJU aplikacije (prije prijave).
///
/// Aplikacija je jedna za sve salone. Na prvom pokretanju korisnik unese
/// aktivacioni kod svog salona — server ga provjeri i vrati brend + funkcije,
/// koje keširamo. Od tada je login stranica obojena bojama tog salona.
///
/// Namjerno je NEUTRALAN (bundlovani logo), jer još ne znamo koji je salon.
class ActivationScreen extends ConsumerStatefulWidget {
  const ActivationScreen({super.key});

  @override
  ConsumerState<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends ConsumerState<ActivationScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    // Vraća poruku greške ili null (uspjeh). Na uspjeh router sam vodi na login.
    final error =
        await ref.read(salonConfigProvider).activate(_codeController.text);

    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      showSnack(context, error, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Neutralni (bundlovani) logo — salon još nije poznat.
                  Center(
                    child: Image.asset(
                      'assets/logo/logo.png',
                      width: 200,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Aktivacija aplikacije',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unesite aktivacioni kod vašeg salona da nastavite.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.hintColor),
                  ),
                  const SizedBox(height: 32),

                  TextFormField(
                    controller: _codeController,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.characters,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'Aktivacioni kod',
                      prefixIcon: Icon(Icons.vpn_key_outlined),
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Unesite aktivacioni kod'
                            : null,
                  ),
                  const SizedBox(height: 24),

                  FilledButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Aktiviraj'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
