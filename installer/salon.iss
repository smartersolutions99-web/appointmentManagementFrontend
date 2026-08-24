; ============================================================================
;  Inno Setup skripta za "Salon Menadžment" (Windows instaler + auto-update)
; ============================================================================
;
;  ZAŠTO: Windows nema prodavnicu aplikacija, pa nadogradnja ide preko malog
;  instalera. Aplikacija ga preuzme i pokrene; instaler zatvori staru verziju,
;  zamijeni fajlove i pokrene novu.
;
;  KAKO SE KORISTI (jednom podesiš, pa ponavljaš pri svakom izdanju):
;    1. Instaliraj Inno Setup (besplatno): https://jrsoftware.org/isdl.php
;    2. Napravi Windows build:   flutter build windows --release
;       (izlaz je u:  build\windows\x64\runner\Release\ )
;    3. Otvori ovaj fajl u Inno Setup-u i klikni "Compile".
;       Dobiješ:  installer\Output\salon-setup-<verzija>.exe
;    4. Taj .exe postavi kao "Release" prilog na GitHub i upiši njegov link
;       u "windows" -> "url" u fajlu version.json.
;
;  PRI SVAKOM NOVOM IZDANJU: promijeni samo MyAppVersion ispod (i pubspec.yaml).
; ============================================================================

#define MyAppName "Salon Menadžment"
#define MyAppVersion "2.0.7"                    ; <-- promijeni pri svakom izdanju
#define MyAppExeName "salon_management.exe"
#define BuildDir "..\build\windows\x64\runner\Release"

[Setup]
; AppId mora ostati ISTI kroz sva izdanja (tako Windows zna da je ista aplikacija).
; Generiši svoj GUID u Inno Setup-u: Tools -> Generate GUID, pa ga zalijepi ovdje.
AppId={{5F1B9E42-3C7A-4D1E-9B2F-8A6C0D4E7F11}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
DefaultDirName={localappdata}\Programs\SalonManagement
DisableProgramGroupPage=yes
OutputDir=Output
OutputBaseFilename=salon-setup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Instalacija u korisnički folder → NE traži administratorska prava (bez UAC prozora).
PrivilegesRequired=lowest
; Ako je aplikacija pokrenuta, zatvori je (da se fajlovi mogu zamijeniti) pa je opet pokreni.
CloseApplications=yes
RestartApplications=yes

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
; Prečica na radnoj površini — standardni Desktop...
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
; ...i DODATNO u OneDrive\Desktop AKO postoji i razlikuje se. Čest je slučaj da
; klijent „ne vidi" prečicu jer OneDrive preusmjeri radnu površinu — ovako je
; pokrivamo na obje lokacije (bez dupliranja kad su iste).
Name: "{code:OneDriveDesktopDir}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Check: HasOneDriveDesktop

[Run]
; Na kraju instalacije automatski pokreni aplikaciju (bešavan „update" doživljaj).
Filename: "{app}\{#MyAppExeName}"; Description: "Pokreni {#MyAppName}"; Flags: nowait postinstall skipifsilent

[Code]
// Putanja OneDrive foldera (ili prazno ako OneDrive nije podesen).
function OneDriveRoot(): String;
begin
  Result := GetEnv('OneDrive');
  if Result = '' then Result := GetEnv('OneDriveConsumer');
  if Result = '' then Result := GetEnv('OneDriveCommercial');
end;

// Putanja OneDrive\Desktop foldera (koristi je OneDriveDesktopDir u [Icons]).
function OneDriveDesktopDir(Param: String): String;
begin
  Result := AddBackslash(OneDriveRoot()) + 'Desktop';
end;

// True samo ako OneDrive\Desktop postoji i RAZLIKUJE se od standardnog Desktopa
// (da ne pravimo duplu precicu kad je radna povrsina vec u OneDrive-u).
function HasOneDriveDesktop(): Boolean;
var
  Od: String;
begin
  Od := OneDriveRoot();
  Result := (Od <> '') and
            DirExists(AddBackslash(Od) + 'Desktop') and
            (CompareText(AddBackslash(Od) + 'Desktop',
                         ExpandConstant('{autodesktop}')) <> 0);
end;
