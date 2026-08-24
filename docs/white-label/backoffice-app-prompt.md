# Backoffice app prompt — white-label salon manager (Flutter)

> **How to use:** create a **fresh Flutter project in a SEPARATE repo** (not the
> salon app) and paste the block below as your task. It consumes the admin
> endpoints from the backend prompt. Keep the stack identical to the salon app so
> the maintainer (a Flutter beginner) can move between the two codebases easily.

---

## Task

```
Build an internal BACKOFFICE Flutter app to manage our white-label salon
platform. It is used by us (the platform operator), NOT by salon staff. It talks
to our existing API and lets a SUPER_SUPER_ADMIN configure each salon's branding,
enabled features, and activation codes.

STACK (match our main app exactly):
- Flutter, Material 3, dark theme by default.
- State: flutter_riverpod (StateNotifier / ChangeNotifier providers).
- Routing: go_router.
- Networking: dio + retrofit (+ pretty_dio_logger), models via freezed +
  json_serializable (build_runner).
- Auth token: flutter_secure_storage.
- Backend base URL selected via --dart-define=APP_ENV (dev|prod), same pattern as
  the main app (default prod). Dev = appointmentmanagement-development.up.railway.app,
  Prod = appointmentmanagement-production-543b.up.railway.app.

PLATFORMS: must build and run on Android, Windows desktop, and Web.

RESPONSIVE: one responsive layout per screen — NavigationRail on wide screens
(width >= 800), Drawer + AppBar on narrow. Do NOT create separate mobile/desktop
widget copies. Centralize the breakpoint in one place.

LANGUAGE: all user-facing text in Montenegrin. Code readable and well-commented
(the maintainer is a Flutter beginner). Material 3 components, no custom design
system needed.

AUTH:
- Login screen (username/password) → POST /api/auth/login (returns a JWT).
- Only SUPER_SUPER_ADMIN may use the app; if the logged-in user is not that role,
  show an "unauthorized" message and log out.
- Store the JWT in flutter_secure_storage; attach it as a Bearer token via a dio
  interceptor (mirror the main app's auth_interceptor: attach token, handle 401 /
  session expiry by sending the user back to login).

SCREENS / FEATURES:

1) Login (super-admin).

2) Salons list:
   - GET /api/admin/salons → show each salon: name + a color swatch of its
     seedColor + whether it has any active activation code.
   - Search/filter by name.
   - "Add salon" (POST /api/admin/salons) if we onboard salons here.
   - Tap a salon → Salon detail.

3) Salon detail — a TabBar with three tabs:

   a) BRANDING (with a LIVE PREVIEW):
      - GET /api/admin/salons/:id/branding to load; PUT to save.
      - Controls: color picker → seedColor (store as "#RRGGBB"),
        brightness toggle (dark/light), border-radius slider (0–32),
        font-family dropdown (a small curated list; null = default),
        login-layout picker (centered | splitImage),
        logo upload → POST /api/admin/salons/:id/logo (multipart) → save
        returned logoUrl, optional login-background upload → POST
        /api/admin/salons/:id/login-background.
      - LIVE PREVIEW pane: render a miniature of the salon LOGIN screen using the
        SAME theming logic the app uses, so the admin sees the real result:
            final scheme = ColorScheme.fromSeed(seedColor: <picked>,
                brightness: <picked>);
            final theme = ThemeData(useMaterial3: true, colorScheme: scheme,
                fontFamily: <picked>, /* rounded inputs/buttons via borderRadius */);
        Show the uploaded logo, a couple of text fields, and a "Prijavi se"
        button inside a Theme(data: theme, ...) so it reflects live edits.
      - "Sačuvaj" (Save) button → PUT branding.

   b) FEATURES:
      - GET /api/admin/feature-catalog for the list of featureKeys.
      - GET /api/admin/salons/:id/features for current enabled set.
      - A switch per featureKey with a human label in Montenegrin
        (inventory→"Zalihe", suppliers→"Dobavljači", products→"Proizvodi",
        purchases→"Nabavke", sales→"Prodaja", reports→"Izvještaji",
        shiftTemplates→"Šabloni smjena", workingHours→"Radno vrijeme",
        assignments→"Raspored zaposlenih", schedule→"Raspored/kalendar").
      - "Sačuvaj" → PUT the full enabled set.

   c) ACTIVATION CODES:
      - GET /api/admin/salons/:id/activation-codes → list with status
        (active/revoked) + lastUsed info.
      - "Generiši novi kod" → POST → show + copy-to-clipboard the new code.
      - Revoke → DELETE /api/admin/activation-codes/:code (confirm first).
      - Short helper text: a code binds a device to this salon on first launch;
        revoking blocks NEW activations but already-activated devices keep working
        from their cache.

MODELS (freezed): SalonSummary, SalonBranding, FeatureCatalog, ActivationCode —
matching the backend README's JSON shapes.

SUGGESTED STRUCTURE:
  lib/core/        config.dart (APP_ENV base url), theme.dart, dio setup
  lib/models/      freezed models above
  lib/services/    api_service (retrofit), auth_controller, providers,
                   token_storage, auth_interceptor
  lib/router/      app_router.dart (login gate) + app_shell.dart (rail/drawer)
  lib/features/    auth/, salons/, branding/, features/, codes/
  lib/shared/      widgets.dart (LoadingView, ErrorView, showSnack, confirmDialog)

DELIVERABLES:
- The app building on Android, Windows, and Web.
- Example build commands:
    flutter build apk     --dart-define=APP_ENV=prod
    flutter build windows --dart-define=APP_ENV=prod
    flutter build web     --dart-define=APP_ENV=prod
  (swap prod→dev for testing against the dev backend)
- A README noting it requires the white-label backend endpoints to be deployed.
```

---

## Notes for the human (not part of the prompt)
- Build this **after** the backend endpoints exist on dev — the backoffice is how
  you'll create the first test salon + activation code to exercise the salon app.
- The live-preview theming intentionally duplicates a *small* slice of the salon
  app's `buildSalonTheme`. If the two ever drift, the salon app is the source of
  truth for how a brand actually renders.
