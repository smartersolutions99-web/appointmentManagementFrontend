import 'package:flutter/material.dart';

/// Zajednička FORMA za prijavu (korisničko ime + lozinka + dugme).
///
/// Namjerno je „čisti UI" bez ikakve logike prijave — svu logiku (poziv servera,
/// stanje učitavanja) drži ekran koji je koristi. Zahvaljujući tome, svi
/// izgledi login stranice (centrirani, sa slikom sa strane, …) dijele ISTU ovu
/// formu i istu logiku prijave — bez dupliranja koda.
class LoginForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;

  /// Da li je prijava u toku (dugme prikazuje spinner i onemogućeno je).
  final bool loading;

  /// Poziva se kada korisnik potvrdi formu (klik na dugme ili Enter u lozinci).
  final VoidCallback onSubmit;

  const LoginForm({
    super.key,
    required this.formKey,
    required this.usernameController,
    required this.passwordController,
    required this.loading,
    required this.onSubmit,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  bool _obscurePassword = true; // Da li je lozinka skrivena.

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: widget.formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Prijavite se da nastavite',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
          const SizedBox(height: 32),

          // Polje za korisničko ime.
          TextFormField(
            controller: widget.usernameController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Korisničko ime',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Unesite korisničko ime'
                : null,
          ),
          const SizedBox(height: 16),

          // Polje za lozinku (sa dugmetom za prikaz/skrivanje).
          TextFormField(
            controller: widget.passwordController,
            obscureText: _obscurePassword,
            onFieldSubmitted: (_) => widget.onSubmit(),
            decoration: InputDecoration(
              labelText: 'Lozinka',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (value) => (value == null || value.isEmpty)
                ? 'Unesite lozinku'
                : null,
          ),
          const SizedBox(height: 24),

          // Dugme za prijavu (prikazuje spinner dok traje).
          FilledButton(
            onPressed: widget.loading ? null : widget.onSubmit,
            child: widget.loading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Prijavi se'),
          ),
        ],
      ),
    );
  }
}
