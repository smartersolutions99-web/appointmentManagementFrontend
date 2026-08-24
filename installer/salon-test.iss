; ============================================================================
;  Inno Setup skripta za "Salon TEST" (Windows instaler za TEST verziju)
; ============================================================================
;
;  ZAŠTO ZASEBAN FAJL: test aplikacija treba da stoji PORED produkcije na istom
;  računaru. Zato ovdje sve mora biti DRUGAČIJE od produkcijskog salon.iss:
;    - drugi AppId  → Windows ih vidi kao dvije razne aplikacije,
;    - drugi folder → instaliraju se odvojeno (ne gaze jedan drugog),
;    - drugo ime    → "Salon TEST" u Start meniju i na prečici.
;
;  Sam .exe se zove isto (salon_management.exe), ali pošto ide u drugi folder
;  sa drugim AppId-jem, produkcija i test rade nezavisno.
;
;  VAŽNO: Windows build MORA biti napravljen za TEST okruženje:
;     flutter build windows --release --dart-define=APP_ENV=dev
;  (to radi skripta release-test.ps1 automatski).
;
;  KAKO SE KORISTI: pokreni  .\release-test.ps1  (gradi build + kompajlira ovo).
;  Ručno: otvori ovaj fajl u Inno Setup-u i klikni "Compile".
; ============================================================================

#define MyAppName "Salon TEST"
#define MyAppVersion "2.0.6"                   ; <-- release-test.ps1 ovo automatski mijenja
#define MyAppExeName "salon_management.exe"
#define BuildDir "..\build\windows\x64\runner\Release"

[Setup]
; DRUGI AppId od produkcije (produkcija koristi 5F1B9E42-...). Ovaj mora ostati
; isti kroz sva test-izdanja, ali RAZLIČIT od produkcijskog.
AppId={{7A2C4E19-8B3D-4F6A-A1C2-D5E8F0B3C6D2}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
; DRUGI folder od produkcije (produkcija ide u ...\Programs\SalonManagement).
DefaultDirName={localappdata}\Programs\SalonManagementTest
DisableProgramGroupPage=yes
OutputDir=Output
OutputBaseFilename=salon-test-setup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Instalacija u korisnički folder → NE traži administratorska prava (bez UAC prozora).
PrivilegesRequired=lowest
; Ako je test aplikacija pokrenuta, zatvori je (da se fajlovi mogu zamijeniti) pa je opet pokreni.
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
; ...i DODATNO u OneDrive\Desktop AKO postoji i razlikuje se (da klijent sigurno
; vidi prečicu i kad OneDrive preusmjeri radnu površinu).
Name: "{code:OneDriveDesktopDir}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Check: HasOneDriveDesktop

[Run]
; Na kraju instalacije automatski pokreni aplikaciju.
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

// True samo ako OneDrive\Desktop postoji i RAZLIKUJE se od standardnog Desktopa.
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
