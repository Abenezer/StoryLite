; StoryLite — simple per-user NSIS installer.
;
; Installs to %LOCALAPPDATA%\Programs\StoryLite: lives on C:, outside
; Program Files, and is writable by the user without elevation. This matters
; for Shorebird (ADR-0012): the updater replaces files inside the install
; directory, which UAC would block under Program Files.
;
; Build (CI):
;   makensis /DVERSION=0.0.1.1 /DSRC=build\windows\x64\runner\Release ^
;            /DOUT=StoryLite-setup.exe windows\installer.nsi

Unicode true
ManifestDPIAware true

!define APPNAME "StoryLite"

!ifndef VERSION
  !define VERSION "0.0.0.0"
!endif
!ifndef SRC
  !define SRC "build\windows\x64\runner\Release"
!endif
!ifndef OUT
  !define OUT "${APPNAME}-setup.exe"
!endif

; VIProductVersion must be exactly X.X.X.X
Name "${APPNAME}"
OutFile "${OUT}"
RequestExecutionLevel user

InstallDir "$LOCALAPPDATA\Programs\${APPNAME}"
InstallDirRegKey HKCU "Software\${APPNAME}" "InstallDir"

VIProductVersion "${VERSION}"
VIAddVersionKey "ProductName" "${APPNAME}"
VIAddVersionKey "FileDescription" "${APPNAME} installer"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "Copyright (C) 2026"

Page directory
Page instfiles

Section ""
  SetOutPath "$INSTDIR"
  File /r "${SRC}\*.*"

  WriteUninstaller "$INSTDIR\Uninstall.exe"

  CreateDirectory "$SMPROGRAMS\${APPNAME}"
  CreateShortcut "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk" "$INSTDIR\storylite.exe"
  CreateShortcut "$DESKTOP\${APPNAME}.lnk" "$INSTDIR\storylite.exe"

  WriteRegStr HKCU "Software\${APPNAME}" "InstallDir" "$INSTDIR"
SectionEnd

Section "un.install"
  RMDir /r "$INSTDIR"
  Delete "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk"
  RMDir "$SMPROGRAMS\${APPNAME}"
  Delete "$DESKTOP\${APPNAME}.lnk"
  DeleteRegKey HKCU "Software\${APPNAME}"
SectionEnd
