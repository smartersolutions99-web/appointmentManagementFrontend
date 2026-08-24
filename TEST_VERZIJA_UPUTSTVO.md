# Test (dev) verzija aplikacije — uputstvo

Ovo objašnjava kako da imaš **dvije aplikacije jednu pored druge** — pravu
(**BarberSS** / **Salon Menadžment**) i test (**BarberSS TEST** / **Salon TEST**) —
na istom telefonu i istom računaru, gdje se svaka **sama ažurira** sa svog kanala,
a test gađa **odvojenu bazu**.

---

## Kako to radi (ukratko)

- Iz **istog koda** grade se dvije varijante („flavor"): `prod` i `dev`.
- **`prod`** = prava aplikacija, gađa produkcijski backend, prava baza salona.
- **`dev`** = test aplikacija, gađa **development** backend (zasebna baza).
- Razlikuju se tako da mogu da stoje zajedno:
  - Android: različit `applicationId` (`...salon_management` vs `...salon_management.dev`),
  - Windows: različit instaler / folder / ime,
  - u aplikaciji: test ima **crvenu „TEST" traku** na vrhu i ime **BarberSS TEST**.
- Okruženje se bira **pri građenju**, komandom (`--dart-define=APP_ENV=dev|prod`) —
  ne dira se kod. Ako se ništa ne navede, podrazumijeva se **prod** (bezbjedno).

### Dva odvojena kanala nadogradnje

| | Produkcija | Test |
|---|---|---|
| Aplikacija | BarberSS / Salon Menadžment | BarberSS TEST / Salon TEST |
| Backend | prod Railway (prava baza) | dev Railway (zasebna baza) |
| Objava | `.\release.ps1` | `.\release-test.ps1` |
| Manifest | `version.json` | `version-test.json` |
| Android fajl | `salon-<verzija>.apk` | `salon-test-<verzija>.apk` |
| Windows fajl | `salon-setup-<verzija>.exe` | `salon-test-setup-<verzija>.exe` |

Svaka aplikacija provjerava **svoj** manifest → test se nadograđuje samo na nove
test verzije, produkcija samo na produkcijske. Nikad se ne miješaju.

---

## Tri nezavisna „prekidača" (VAŽNO da se ne pobrka)

| Radnja | Komanda | Ko to vidi? |
|---|---|---|
| 1. Sačuvaš kod | `git commit` | **niko** — samo tvoj računar / istorija |
| 2. Objaviš na TEST | `.\release-test.ps1` | samo tvoje **test** aplikacije |
| 3. Objaviš na PROD | `.\release.ps1` | **pravi saloni** |

- `git commit` **nije** objava — samo čuva kod. Dobro je da commit-uješ da ti rad
  ne visi u vazduhu, ali sam po sebi ne šalje ništa nijednom korisniku.
- Možeš raditi **1 i 2 koliko god hoćeš bez 3.** Napišeš funkciju → objaviš na
  test → probaš → i dok ne pokreneš `.\release.ps1`, produkcija je ne vidi.

---

## ✅ Kako objaviti test verziju (jednom komandom)

U folderu projekta (`AppointmentManagement`) otvori PowerShell:

```powershell
.\release-test.ps1 -Version "1.9.0" -Notes "Sta je novo u testu."
```

Za **obaveznu** test nadogradnju (nema dugme „Kasnije"):

```powershell
.\release-test.ps1 -Version "1.9.0" -Notes "Vazna izmjena." -Mandatory
```

Skripta sama: podigne verziju, napravi **dev** APK + Windows instaler „Salon TEST",
okači ih u releases repo pod `test-` imenima, napravi **`version-test.json`** i
pošalje na GitHub. Produkcijski `version.json` **ostaje netaknut**.

Kad završi, sačuvaj i glavni projekat (mijenjaju se `pubspec.yaml` i `salon-test.iss`):

```bash
git add -A && git commit -m "Test verzija 1.9.0"
```

> ⚠️ U `-Notes` **ne koristi znak navodnika** (`"`) — pokvari `version-test.json`.

---

## Prvi put (bootstrap) — instaliraj test app ručno

Prvi put nema odakle da se „nadogradi", pa se test aplikacija instalira ručno
(kao i produkcija prvi put). Nakon prve objave (`.\release-test.ps1 -Version "1.9.0"`):

- **Android:** prebaci `salon-test-1.9.0.apk` na telefon i otvori ga. Instalira se
  kao **BarberSS TEST**, pored prave aplikacije. (Telefon će jednom tražiti dozvolu
  „instaliranje nepoznatih aplikacija" → dozvoli.)
- **Windows:** pokreni `salon-test-setup-1.9.0.exe`. Instalira se kao **Salon TEST**
  u zaseban folder, pored produkcije.

Poslije toga, svaka nova `.\release-test.ps1` verzija se **sama** ponudi test
aplikaciji pri sljedećoj prijavi.

---

## Svakodnevni razvoj (bez objave)

Kad samo hoćeš da pokreneš test lokalno dok radiš:

```bash
flutter run --flavor dev --dart-define=APP_ENV=dev
```

Ili napravi samo test APK (bez objave), pa ga sam prebaci na telefon:

```bash
flutter build apk --release --flavor dev --dart-define=APP_ENV=dev
```
Izlaz: `build\app\outputs\flutter-apk\app-dev-release.apk`

> **Napomena:** otkako postoje flavori, `flutter run`/`build` na **Androidu** traži
> `--flavor`. Na **Windows-u** ostaje `flutter run -d windows` (Windows nema flavore).

---

## Produkcija radi kao i do sad

Produkcijska objava je nepromijenjena za tebe:

```powershell
.\release.ps1 -Version "1.9.0" -Notes "Sta je novo."
```

(Interno skripta sad dodaje `--flavor prod` — to je bilo obavezno čim su uvedeni
flavori. Ništa se ne mijenja u načinu na koji je ti koristiš.)

---

## Treba li mi git grana za sve ovo?

**Za samu test aplikaciju — NE.** Test i prod su isti kod, ista grana (`main`),
razlikuju se samo po tome kako ih sagradiš.

**Grana je korisna samo u ovom slučaju:** kad rizičnu novu funkciju hoćeš da
isprobaš u testu, a **usput bi mogao morati** da objaviš nešto na produkciju prije
nego što je ta funkcija gotova.

Zašto: test i prod grade **isti kod**. Ako nedovršena funkcija stoji na `main`, a
odjednom moraš hitno na prod, `.\release.ps1` bi povukao i tu nedovršenu funkciju.
Grana drži `main` „čistim / spremnim za objavu", pa uvijek možeš iscijediti prod
popravku bez nedovršene stvari.

- Radiš jednu po jednu stvar, bez hitnih prod-popravki u međuvremenu →
  **grana ne treba**, samo test-objavljuj dok ne valja, pa onda prod.
- Očekuješ prod objavu **usput** dok je nešto veliko nedovršeno → drži to na grani.

---

## ⚠️ Važno — zapamti

- **Verzija mora da RASTE da bi update okinuo.** Da bi test aplikacija ponudila
  nadogradnju, `-Version` mora da poraste (npr. `1.9.0` → `1.9.1`). Ponavljanje
  iste verzije samo diže interni build broj i **ne** okida prompt. (Isto pravilo
  kao produkcija.)
- **Verzija u `pubspec.yaml` je zajednička** za oba kanala — i `release.ps1` i
  `release-test.ps1` je guraju naprijed. To je uredu; bitno je samo da uvijek ide
  naprijed (npr. test 1.9.0 → prod 1.9.0 → test 1.9.1 …).
- **Zasebna baza:** test gađa development backend. Provjeri da development Railway
  servis zaista ima **svoju** bazu, odvojenu od produkcije — inače test nije izolovan.
- **Android potpis:** i test APK se mora praviti na **ovom** računaru (isti potpisni
  ključ), inače telefon ne dozvoli nadogradnju („App not installed").
- **Windows prvi put:** instaler nije potpisan → Windows pokaže „Windows protected
  your PC" → *More info → Run anyway*. Normalno.
- Poslije svake test objave **commit-uj i glavni projekat** (`pubspec.yaml` i
  `salon-test.iss` se mijenjaju).

---

## Gdje je šta (za snalaženje)

| Fajl | Šta radi |
|---|---|
| `lib/core/config.dart` | Bira backend (`APP_ENV`) i manifest kanal (`version.json` / `version-test.json`). |
| `android/app/build.gradle.kts` | Flavori `prod`/`dev` (dev dobija `.dev` applicationId i ime „BarberSS TEST"). |
| `installer/salon.iss` | Windows instaler — **produkcija**. |
| `installer/salon-test.iss` | Windows instaler — **test** (drugi AppId / folder / ime). |
| `release.ps1` | Objavi **produkciju**. |
| `release-test.ps1` | Objavi **test**. |
| `lib/router/app_shell.dart` | Crvena „TEST" traka u dev buildu. |
