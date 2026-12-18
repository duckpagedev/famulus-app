; The Windows installer (Inno Setup 6). Built by the release workflow:
;   ISCC /DAppVersion=<version> /DArch=<x64|arm64> /DSourceDir=<release folder> /DOutputDir=<dir> windows\packaging\famulus.iss
; Installs for the current user by default (no administrator needed); the dialog offers all users.
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef Arch
  #define Arch "x64"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\" + Arch + "\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\dist"
#endif

[Setup]
AppId={{6F3C2B1E-5A47-4C8E-9B2D-7E1F0A9C4D21}
AppName=Famulus
AppVersion={#AppVersion}
AppVerName=Famulus {#AppVersion}
AppPublisher=duckpage
AppPublisherURL=https://github.com/duckpage/famulus-app
DefaultDirName={autopf}\Famulus
DefaultGroupName=Famulus
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
#if Arch == "arm64"
ArchitecturesAllowed=arm64
ArchitecturesInstallIn64BitMode=arm64
#else
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
#endif
OutputDir={#OutputDir}
OutputBaseFilename=Famulus-{#AppVersion}-windows-{#Arch}-setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\famulus.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "it"; MessagesFile: "compiler:Languages\Italian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Famulus"; Filename: "{app}\famulus.exe"
Name: "{autodesktop}\Famulus"; Filename: "{app}\famulus.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\famulus.exe"; Description: "{cm:LaunchProgram,Famulus}"; Flags: nowait postinstall skipifsilent
