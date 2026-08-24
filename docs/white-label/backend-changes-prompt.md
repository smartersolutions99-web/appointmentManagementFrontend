# Backend prompt — white-label salon config + activation

> **How to use:** open a coding session on the **backend repository** (the
> Railway-hosted API that serves the salon app) and paste the block below as your
> task. Adapt everything to that repo's existing framework, ORM/database, and
> conventions — this describes the **contract and behavior**, not a specific
> implementation. If your backend stack is known, tell your agent up front (e.g.
> "this is a Node/Express + Postgres/Prisma service") so it can be concrete.

---

## Task

```
We are turning our existing multi-salon appointment backend into a WHITE-LABEL
platform. The mobile/desktop client is now ONE shared build (no per-salon
builds). Each salon's branding and enabled features live HERE on the server and
are delivered to the client after a one-time activation step. A separate
BACKOFFICE admin app (built elsewhere) will manage all of this through the admin
endpoints below.

Reuse what already exists — do NOT reinvent tenant identity:
- JWT auth (POST /api/auth/login already returns a token with role + employeeId +
  sellingPlaceId).
- Roles including SUPER_SUPER_ADMIN (already used for cross-salon impersonation).
- Business/salon identity via sellingPlaceId.
- Existing quirk to preserve: NON-admin users must NOT be required to send an
  employeeId param (it returns 403 ACCESS_DENIED); the server derives identity
  from the JWT. Keep that rule for the new endpoints.

Match our existing code style, validation approach, and error response format.

────────────────────────────────────────────────────────────────────────
1) DATA MODEL (new, one per salon/business — key off the existing salon id)
────────────────────────────────────────────────────────────────────────
- SalonBranding (1:1 with salon):
    salonId (unique FK), seedColor (hex string e.g. "#6750A4"),
    brightness ('dark' | 'light'), borderRadius (number, default 12),
    fontFamily (nullable string), loginLayout ('centered' | 'splitImage'),
    logoUrl (nullable), loginBackgroundUrl (nullable).
- SalonFeature entitlements: rows of (salonId, featureKey, enabled).
    featureKey comes from a FIXED catalog we control. Start with:
    inventory, suppliers, products, purchases, sales, reports,
    shiftTemplates, workingHours, assignments, schedule.
    Expose this catalog list somewhere the backoffice can read it.
- ActivationCode:
    code (unique, unguessable, 8–10 chars, e.g. base32 no ambiguous chars),
    salonId (FK), active (bool, default true), createdAt, revokedAt (nullable),
    lastUsedDeviceLabel (nullable), lastUsedAt (nullable).

Provide sane defaults so an existing salon with no branding row still returns a
valid default config (don't 500 on missing branding).

────────────────────────────────────────────────────────────────────────
2) PUBLIC ENDPOINT — activation (NO auth; RATE-LIMITED; brute-force protected)
────────────────────────────────────────────────────────────────────────
POST /api/activation/redeem
  body: { "code": "BELLA7F3K", "deviceLabel": "Flutter aplikacija" }
  200 → the SalonConfig JSON (exact shape in section 5) for that code's salon.
        Update lastUsedDeviceLabel + lastUsedAt.
  404  → unknown code.  410 → revoked/inactive code.
  Security: strict rate limit per IP + per code; codes must be unguessable;
  never leak whether a salon exists for a malformed code beyond 404/410.

────────────────────────────────────────────────────────────────────────
3) AUTHENTICATED ENDPOINT — config refresh (any logged-in user)
────────────────────────────────────────────────────────────────────────
GET /api/salon/config
  → the SAME SalonConfig JSON, for the CALLER'S OWN salon (derived from JWT).
  The client calls this after each successful login and on app resume so
  backoffice edits propagate without re-activation. Non-admins send no
  employeeId (see quirk above).

────────────────────────────────────────────────────────────────────────
4) ADMIN ENDPOINTS — for the backoffice (SUPER_SUPER_ADMIN only)
────────────────────────────────────────────────────────────────────────
GET    /api/admin/salons                       list salons (+ branding summary + color)
POST   /api/admin/salons                       create a salon (if we onboard via backoffice)
GET    /api/admin/salons/:id/branding          read branding
PUT    /api/admin/salons/:id/branding          update branding
GET    /api/admin/salons/:id/features          read feature entitlements
PUT    /api/admin/salons/:id/features          update entitlements (full set)
GET    /api/admin/feature-catalog              the fixed featureKey catalog
GET    /api/admin/salons/:id/activation-codes  list codes (+ status, lastUsed)
POST   /api/admin/salons/:id/activation-codes  generate a new code → returns it
DELETE /api/admin/activation-codes/:code       revoke (set active=false, revokedAt)
POST   /api/admin/salons/:id/logo              multipart image upload → returns { logoUrl }
POST   /api/admin/salons/:id/login-background  multipart image upload → returns { loginBackgroundUrl }

All admin routes strictly gated to SUPER_SUPER_ADMIN. Validate hex colors,
enum values (brightness, loginLayout), and featureKeys against the catalog.

────────────────────────────────────────────────────────────────────────
5) SalonConfig JSON SHAPE (the single contract shared by app + backoffice)
────────────────────────────────────────────────────────────────────────
{
  "id": "bella",
  "name": "Bella Hair",
  "logoUrl": "https://.../salons/bella/logo.png",
  "brand": {
    "seedColor": "#B76E79",
    "brightness": "dark",
    "borderRadius": 20,
    "fontFamily": null,
    "loginLayout": "splitImage",
    "loginBackgroundUrl": null
  },
  "features": ["inventory", "reports", "suppliers", "sales"]
}
- features is the list of ENABLED featureKeys (omit disabled ones).
- URLs must be absolute and publicly fetchable by the app (no auth) so the
  login screen can show the logo before the user logs in.

────────────────────────────────────────────────────────────────────────
6) ASSET HOSTING
────────────────────────────────────────────────────────────────────────
Store uploaded logo/background images and serve them via stable, public,
absolute URLs (static dir, bucket, or CDN). The app downloads and caches them
for offline use, so the URL should stay stable for a given image (or change when
the image changes so the app can detect it).

────────────────────────────────────────────────────────────────────────
DELIVERABLES
────────────────────────────────────────────────────────────────────────
- Migrations for the three new tables.
- The endpoints above with validation + auth guards + rate limiting.
- A short README documenting every route and the SalonConfig JSON shape — the
  app and the backoffice both depend on this contract verbatim.
- Deploy to the DEV backend first
  (appointmentmanagement-development.up.railway.app) so the app and backoffice
  can integrate against dev before anything touches prod.
```

---

## Notes for the human (not part of the prompt)
- The app selects dev vs prod backend via `--dart-define=APP_ENV=dev`, so testing
  against the dev deploy needs no app-side changes.
- The client contract (freezed models) mirrors section 5 exactly — if the
  backend agent changes any field name, tell me so I keep the app in sync.
