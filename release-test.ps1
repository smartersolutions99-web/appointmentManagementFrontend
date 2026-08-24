# ============================================================================
#  release-test.ps1  -  Objavi novu TEST verziju (Android + Windows) jednom komandom.
#
#  ISTO kao release.ps1, ALI za TEST kanal:
#   - Gradi flavor "dev" + dev backend (--dart-define=APP_ENV=dev).
#   - Fajlovi idu kao salon-test-*.apk / salon-test-setup-*.exe.
#   - Pravi ZASEBAN manifest version-test.json (prod version.json se NE dira).
#   => Test aplikacija ("BarberSS TEST" / "Salon TEST") se sama nadograđuje
#      SAMO na nove TEST verzije, nikad na produkciju.
#
#  KAKO SE POKRECE (iz foldera projekta):
#     .\release-test.ps1 -Version "1.9.0" -Notes "Sta je novo u testu."
#
#  OBAVEZNA nadogradnja (test korisnik MORA da azurira):
#     .\release-test.ps1 -Version "1.9.0" -Notes "Vazna izmjena." -Mandatory
#
#  VAZNO:
#   - Da bi se pojavio prompt za nadogradnju, versionNAME mora da PORASTE
#     (1.9.0 -> 1.9.1). Ponavljanje iste verzije samo dize build broj i NE
#     okida update (isto pravilo kao kod produkcije).
#   - Verzija u pubspec.yaml je ZAJEDNICKA sa produkcijom (jedan brojac). I test
#     i prod je samo GURAJU naprijed — to je uredu, bitno je da uvijek raste.
#   - u -Notes NE koristi znak navodnika (") - pokvari version-test.json.
# ============================================================================
param(
  [Parameter(Mandatory = $true)][string]$Version,
  [string]$Notes = "Nova test verzija.",
  [switch]$Mandatory,
  [string]$ReleasesRepo = "C:\Users\djuro\SalonReleases\AppointmentManagementApps"
)

$iscc = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
$base = "https://raw.githubusercontent.com/smartersolutions99-web/AppointmentManagementApps/main"

# Pise tekst kao UTF-8 BEZ BOM-a (sa BOM-om aplikacija ne moze da procita manifest).
function Write-Utf8NoBom($path, $text) {
  $full = [System.IO.Path]::GetFullPath($path)
  [System.IO.File]::WriteAllText($full, $text, (New-Object System.Text.UTF8Encoding($false)))
}

# --- Provjere prije pocetka ---
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw "Verzija mora biti oblika X.Y.Z (npr. 1.9.0)." }
if (-not (Test-Path $iscc)) { throw "Ne nalazim Inno Setup: $iscc" }
if (-not (Test-Path $ReleasesRepo)) { throw "Ne nalazim releases repo: $ReleasesRepo  (kloniraj ga prvo)." }

# --- 1. Podigni verziju u pubspec.yaml (zajednicki brojac sa produkcijom) ---
$pub = Get-Content "pubspec.yaml" -Raw -Encoding UTF8
if ($pub -notmatch 'version:\s*\d+\.\d+\.\d+\+(\d+)') { throw "Ne mogu da procitam verziju iz pubspec.yaml." }
$newBuild = [int]$Matches[1] + 1
$pub = $pub -replace 'version:\s*\d+\.\d+\.\d+\+\d+', "version: $Version+$newBuild"
Write-Utf8NoBom "pubspec.yaml" $pub
Write-Host "1/8  pubspec.yaml  ->  $Version+$newBuild" -ForegroundColor Cyan

# --- 2. Podigni verziju u installer\salon-test.iss ---
$iss = Get-Content "installer\salon-test.iss" -Raw -Encoding UTF8
$iss = $iss -replace '#define MyAppVersion "\d+\.\d+\.\d+"', "#define MyAppVersion `"$Version`""
Write-Utf8NoBom "installer\salon-test.iss" $iss
Write-Host "2/8  salon-test.iss  ->  $Version" -ForegroundColor Cyan

# --- Ocisti stare build fajlove ---
# VAZNO: bez ovoga Gradle zna da iskoristi ZASTARIO Dart kod (kes) i napravi
# APK sa starom logikom. flutter clean garantuje svjez build.
Write-Host "Ciscenje (flutter clean)..." -ForegroundColor Cyan
flutter clean
if ($LASTEXITCODE -ne 0) { throw "flutter clean nije uspio." }

# --- 3. Android APK (TEST: flavor dev + dev backend) ---
Write-Host "3/8  Gradim TEST Android APK (flavor dev, moze potrajati par minuta)..." -ForegroundColor Cyan
flutter build apk --release --flavor dev --dart-define=APP_ENV=dev
if ($LASTEXITCODE -ne 0) { throw "TEST APK build nije uspio." }

# --- 4. Windows aplikacija (TEST: dev backend) ---
Write-Host "4/8  Gradim TEST Windows aplikaciju..." -ForegroundColor Cyan
flutter build windows --release --dart-define=APP_ENV=dev
if ($LASTEXITCODE -ne 0) { throw "TEST Windows build nije uspio." }

# --- 5. Windows instaler (Salon TEST) ---
Write-Host "5/8  Pravim TEST Windows instaler..." -ForegroundColor Cyan
& $iscc "installer\salon-test.iss"
if ($LASTEXITCODE -ne 0) { throw "Inno Setup (test) nije uspio." }

# --- 6. Kopiraj fajlove u releases repo (test-* imena, da ne gaze produkciju) ---
Copy-Item "build\app\outputs\flutter-apk\app-dev-release.apk" "$ReleasesRepo\apk\salon-test-$Version.apk" -Force -ErrorAction Stop
Copy-Item "installer\Output\salon-test-setup-$Version.exe" "$ReleasesRepo\windows\salon-test-setup-$Version.exe" -Force -ErrorAction Stop
Write-Host "6/8  Test fajlovi kopirani u repo." -ForegroundColor Cyan

# --- 7. Napravi version-test.json (ZASEBAN manifest, prod version.json se ne dira) ---
if ($Mandatory) { $minVersion = $Version } else { $minVersion = "1.0.0" }
$json = @"
{
  "android": {
    "latestVersion": "$Version",
    "minVersion": "$minVersion",
    "url": "$base/apk/salon-test-$Version.apk"
  },
  "windows": {
    "latestVersion": "$Version",
    "minVersion": "$minVersion",
    "url": "$base/windows/salon-test-setup-$Version.exe"
  },
  "notes": "$Notes"
}
"@
Write-Utf8NoBom "$ReleasesRepo\version-test.json" $json
Write-Host "7/8  version-test.json napravljen (obavezna nadogradnja = $($Mandatory.IsPresent))." -ForegroundColor Cyan

# --- 8. Posalji na GitHub ---
Write-Host "8/8  Saljem na GitHub..." -ForegroundColor Cyan
Push-Location $ReleasesRepo
git add -A
git commit -m "TEST verzija $Version"
git push origin main
$pushOk = ($LASTEXITCODE -eq 0)
Pop-Location
if (-not $pushOk) { throw "git push nije uspio - provjeri internet / pristup repou." }

Write-Host ""
Write-Host "======================================================================" -ForegroundColor Green
Write-Host " GOTOVO! TEST verzija $Version je objavljena." -ForegroundColor Green
Write-Host " Test aplikacije (BarberSS TEST / Salon TEST) dobijaju prompt pri" -ForegroundColor Green
Write-Host " sljedecoj prijavi. Produkcija je NETAKNUTA." -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Green
Write-Host ""
Write-Host "NE ZABORAVI: commit-uj i glavni projekat (pubspec.yaml i salon-test.iss su izmijenjeni)." -ForegroundColor Yellow
