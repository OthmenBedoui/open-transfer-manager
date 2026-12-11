#ifndef AppVersion
  #define AppVersion "0.3.0"
#endif
#ifndef AppIdentity
  #define AppIdentity "{{F390B4CB-96AC-4D1E-9302-4CC6F06443BB}"
#endif
#define Root AddBackslash(SourcePath) + ".."
; yt-dlp, ffmpeg and ffprobe are inside the setup when the build script put them in
; dist\windows\tools (it does by default), so videos and MP3 work without a download.
#if FileExists(Root + "\dist\windows\tools\ffmpeg.exe")
  #define BundledMedia
#endif
[Setup]
AppId={#AppIdentity}
AppName=Open Transfer Manager
AppVersion={#AppVersion}
AppPublisher=Open Transfer Manager contributors
AppPublisherURL=https://github.com/OthmenBedoui/open-transfer-manager
#ifdef ChromeStoreId
DefaultDirName={autopf}\Open Transfer Manager
#else
DefaultDirName={localappdata}\Programs\Open Transfer Manager
#endif
DefaultGroupName=Open Transfer Manager
#ifdef ChromeStoreId
PrivilegesRequired=admin
#else
PrivilegesRequired=lowest
#endif
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
OutputDir={#Root}\dist\windows
OutputBaseFilename=OTM-Setup-{#AppVersion}
SetupIconFile={#Root}\dist\windows\otm.ico
UninstallDisplayIcon={app}\otm.ico
LicenseFile={#Root}\LICENSE
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
AppMutex=OpenTransferManagerSetup
[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
[Tasks]
#ifdef BundledMedia
Name: "tools"; Description: "Download rclone and update yt-dlp (Send and Transfer; about 30 MB, checked against official checksums)"
#else
Name: "tools"; Description: "Download yt-dlp, ffmpeg and rclone (videos, MP3, Send and Transfer; about 200 MB, checked against official checksums)"
#endif
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked
[Files]
Source: "{#Root}\target\release\otm.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Root}\target\release\otm-uninstall.exe"; DestDir: "{app}"; DestName: "Desinstaller OTM.exe"; Flags: ignoreversion
Source: "{#Root}\dist\windows\otm.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Root}\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Root}\assets\fonts\Inter-OFL.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "{#Root}\assets\fonts\NotoSansArabic-OFL.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "{#Root}\docs\BROWSER_EXTENSIONS.md"; DestDir: "{app}\extensions"; Flags: ignoreversion
Source: "{#Root}\dist\extension\chromium\*"; DestDir: "{app}\extensions\chromium"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Root}\dist\extension\firefox\*"; DestDir: "{app}\extensions\firefox"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Root}\dist\extension\distribution.json"; DestDir: "{app}\extensions"; Flags: ignoreversion
Source: "{#Root}\dist\windows\payload\*"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
#ifdef BundledMedia
; Where the app keeps its tools (paths::tools_dir), so "Update now" can replace yt-dlp.
; A copy already there (maybe newer) is kept; uninstalling leaves them, like the app's data.
Source: "{#Root}\dist\windows\tools\yt-dlp.exe"; DestDir: "{userappdata}\OpenTransferManager\tools"; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#Root}\dist\windows\tools\ffmpeg.exe"; DestDir: "{userappdata}\OpenTransferManager\tools"; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#Root}\dist\windows\tools\ffprobe.exe"; DestDir: "{userappdata}\OpenTransferManager\tools"; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#Root}\dist\windows\tools\ffmpeg-LICENSE.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion skipifsourcedoesntexist
#endif
[Icons]
Name: "{group}\Open Transfer Manager"; Filename: "{app}\otm.exe"; IconFilename: "{app}\otm.ico"
Name: "{group}\Browser extensions"; Filename: "{app}\extensions"
Name: "{group}\Installer extension Chrome"; Filename: "{app}\otm.exe"; Parameters: "--install-chrome-extension"; IconFilename: "{app}\otm.ico"
Name: "{group}\Desinstaller Open Transfer Manager"; Filename: "{app}\Desinstaller OTM.exe"; IconFilename: "{app}\otm.ico"
Name: "{autodesktop}\Open Transfer Manager"; Filename: "{app}\otm.exe"; IconFilename: "{app}\otm.ico"; Tasks: desktopicon
[Run]
Filename: "{app}\otm.exe"; Parameters: "install-tools"; StatusMsg: "Installing helper programs (yt-dlp, ffmpeg, rclone)..."; Tasks: tools; Flags: runhidden waituntilterminated runasoriginaluser
Filename: "{app}\otm.exe"; Parameters: "register-browsers --force"; Flags: runhidden waituntilterminated
#ifdef ChromeStoreId
Filename: "{app}\otm.exe"; Parameters: "register-browsers --machine"; Flags: runhidden waituntilterminated
#endif
Filename: "{app}\otm.exe"; Parameters: "--install-chrome-extension"; Description: "Installer / configurer l’extension Chrome"; Flags: nowait postinstall skipifsilent
[UninstallRun]
Filename: "{app}\otm.exe"; Parameters: "unregister-browsers"; Flags: runhidden waituntilterminated; RunOnceId: "RemoveBrowserBridge"
#ifdef ChromeStoreId
Filename: "{app}\otm.exe"; Parameters: "unregister-browsers --machine"; Flags: runhidden waituntilterminated; RunOnceId: "RemoveMachineBrowserBridge"
[Registry]
Root: HKLM32; Subkey: "Software\Google\Chrome\Extensions\{#ChromeStoreId}"; ValueType: string; ValueName: "update_url"; ValueData: "https://clients2.google.com/service/update2/crx"; Flags: uninsdeletekey
#endif
