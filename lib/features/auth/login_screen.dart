import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/salon/salon_config.dart';
import '../../core/salon/salon_logo_image.dart';
import '../../core/salon/salon_provider.dart';
import '../../services/providers.dart';
import '../../shared/widgets.dart';
import 'login/centered_login_layout.dart';
import 'login/login_form.dart';
import 'login/split_image_login_layout.dart';

/// Ekran za prijavu korisnika.
///
/// Drži SVU logiku prijave (polja, učitavanje, poziv servera). Izgled bira po
/// brendu salona (`loginLayout`), ali svaki izgled dijeli ISTU [LoginForm] i
/// isti `_submit` — pa nema dupliranja logike prijave po salonu.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Kontroleri čuvaju tekst koji korisnik unese.
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  // Ključ forme — omogućava validaciju svih polja odjednom.
  final _formKey = GlobalKey<FormState>();

  bool _loading = false; // Da li je prijava u toku.

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Pokušaj prijave kada korisnik potvrdi formu.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    // Pozovi prijavu. Vraća poruku greške ili null (uspjeh).
    final error = await ref.read(authControllerProvider).login(
          _usernameController.text.trim(),
          _passwordController.text,
        );

    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      showSnack(context, error, isError: true);
      return;
    }

    // Uspjeh: osvježi konfiguraciju salona (da izmjene iz backoffice-a stignu),
    // a router automatski prebacuje na početnu stranicu.
    ref.read(salonConfigProvider).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(salonConfigProvider).config;

    // Logo salona (keširani fajl → mreža → bundlovani rezervni).
    final logo = salonLogoImage(
      salon?.logoCachePath,
      salon?.logoUrl,
      width: 260,
    );

    final form = LoginForm(
      formKey: _formKey,
      usernameController: _usernameController,
      passwordController: _passwordController,
      loading: _loading,
      onSubmit: _submit,
    );

    // Izbor izgleda po brendu salona (podrazumijevano: centrirani).
    if (salon?.brand.isSplitImageLogin ?? false) {
      return SplitImageLoginLayout(
        logo: logo,
        form: form,
        backgroundUrl: salon?.brand.loginBackgroundUrl,
      );
    }
    return CenteredLoginLayout(logo: logo, form: form);
  }
}
