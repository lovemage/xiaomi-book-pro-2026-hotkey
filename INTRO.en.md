# OEM Hotkey Redirect

`OEM Hotkey Redirect` is a small workflow and script set for redirecting laptop vendor hotkeys that normal remapping tools cannot see.

Some laptop keys are not normal keyboard events. They are handled by firmware, ACPI/EC events, or a vendor service. On a Xiaomi Book Pro 14, the Xiaomi hotkey launched `XiaomiPcManager.exe --open_controlcenter`, but Xiaomi PC Manager crashed. Replacing that target with a small launcher shim made the same key open Codex.

## What It Can Launch

The shim generator supports:

- Codex
- Claude Desktop
- VS Code / VS Code Insiders
- Any Start menu / Microsoft Store AppID
- Any executable path

## Basic Usage

Find whether the key is visible to Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Capture-Key.ps1
```

Build a shim:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Codex -OutputPath .\XiaomiPcManager.exe
```

Other targets:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Claude -OutputPath .\XiaomiPcManager.exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target VSCode -OutputPath .\XiaomiPcManager.exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target CustomCommand -Command "C:\Windows\System32\notepad.exe" -OutputPath .\XiaomiPcManager.exe
```

Replace the vendor target from an elevated PowerShell window, after backing up the original exe.

## Restore

Copy the original exe back over the shim. Vendor updates may overwrite the shim.

