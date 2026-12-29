; Per-user installer: no admin prompt. The folder is fixed so that uninstalling can safely remove all of it.
; Saves live in %APPDATA%\Kithwild and are left alone.
Unicode true
!include "MUI2.nsh"
Name "Kithwild"
OutFile "..\dist\Kithwild-Setup-0.1.1.exe"
InstallDir "$LOCALAPPDATA\Programs\Kithwild"
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetCompressorDictSize 64
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Kithwild"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Kithwild.exe"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Section
  SetOutPath "$INSTDIR"
  File /r /x dxcompiler.dll /x dxil.dll "dist\win-unpacked\*" ; those two are for WebGPU, the game uses WebGL
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\Kithwild.lnk" "$INSTDIR\Kithwild.exe"
  CreateShortcut "$DESKTOP\Kithwild.lnk" "$INSTDIR\Kithwild.exe"
  WriteRegStr HKCU "${KEY}" "DisplayName" "Kithwild"
  WriteRegStr HKCU "${KEY}" "DisplayVersion" "0.1.1"
  WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\Kithwild.exe"
  WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
SectionEnd

Section "Uninstall"
  Delete "$SMPROGRAMS\Kithwild.lnk"
  Delete "$DESKTOP\Kithwild.lnk"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "${KEY}"
SectionEnd
