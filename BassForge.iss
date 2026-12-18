; BASSFORGE installer script for Inno Setup 6.x
; Build the app first:
;   dotnet publish src\BassForge.App\BassForge.App.csproj -c Release -r win-x64 --self-contained true ^
;     -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:DebugType=none -o artifacts\publish\win-x64
; Then compile this script with ISCC.exe (see installer\build-installer.ps1).

#define AppName "BASSFORGE"
#define AppVersion "1.0.0"
#define AppPublisher "BassForge"
#define AppExeName "BassForge.exe"
#define ProjectRoot ".."

[Setup]
AppId={{8E5B1C7A-4F3D-4B0E-9B7A-2D6C1F9E4A55}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
VersionInfoVersion=1.0.0.0
VersionInfoProductName={#AppName}
VersionInfoDescription=BASSFORGE - Real-Time Bass Engine Setup
DefaultDirName={autopf}\BassForge
DefaultGroupName=BassForge
DisableProgramGroupPage=yes
DisableDirPage=no
AllowNoIcons=yes
; Per-user install: no UAC prompt; {autopf} resolves to %LOCALAPPDATA%\Programs\BassForge.
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#ProjectRoot}\artifacts\installer
OutputBaseFilename=BassForge-Setup-{#AppVersion}
SetupIconFile={#ProjectRoot}\src\BassForge.App\Assets\app.ico
UninstallDisplayIcon={app}\{#AppExeName}
UninstallDisplayName={#AppName} {#AppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
MinVersion=10.0.17763
CloseApplications=yes
RestartApplications=no
SetupLogging=yes
LicenseFile={#ProjectRoot}\LICENSE.txt

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked
Name: "launchapp"; Description: "Launch {#AppName} now"; GroupDescription: "After installation:"; Flags: checkedonce

[Files]
Source: "{#ProjectRoot}\artifacts\publish\win-x64\{#AppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ProjectRoot}\README.md"; DestDir: "{app}"; Flags: ignoreversion isreadme
Source: "{#ProjectRoot}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ProjectRoot}\docs\*.md"; DestDir: "{app}\docs"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Comment: "Real-time bass engine and subwoofer visualizer"
Name: "{group}\README"; Filename: "{app}\README.md"
Name: "{group}\Uninstall {#AppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Comment: "Real-time bass engine and subwoofer visualizer"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "Launch {#AppName}"; Flags: nowait postinstall skipifsilent; Tasks: launchapp
Filename: "{app}\README.md"; Description: "Open the README"; Flags: shellexec nowait postinstall skipifsilent unchecked

[UninstallDelete]
Type: filesandordirs; Name: "{app}\docs"

; User settings in %APPDATA%\BassForge (settings.json, presets.json) are intentionally
; left in place on uninstall so custom presets and tuning survive reinstalls.
