# OEM Hotkey Redirect

Redirect Windows laptop OEM hotkeys that are handled by vendor services instead of normal keyboard events.

This was proven on a Xiaomi Book Pro 14 where the Xiaomi hotkey launched `XiaomiPcManager.exe --open_controlcenter`, but Xiaomi PC Manager crashed in `Microsoft.ui.xaml.dll`. Replacing the hardcoded target with a small shim made the hotkey launch Codex.

## Diagnose

Capture whether the key emits a normal keyboard event:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Capture-Key.ps1
```

If normal keys appear but the OEM key does not, it is likely handled by EC/ACPI/vendor service.

## Find a Store App ID

```powershell
Get-StartApps | Where-Object { $_.Name -match "Codex" }
```

Example:

```text
OpenAI.Codex_2p2nqsd0c76g0!App
```

## Build a Shim

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 `
  -Target Codex `
  -OutputPath ".\XiaomiPcManager.exe"
```

Target examples:

```powershell
# Codex
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Codex -OutputPath .\XiaomiPcManager.exe

# Claude Desktop, auto-detected from Start Apps
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Claude -OutputPath .\XiaomiPcManager.exe

# VS Code or VS Code Insiders, auto-detected from PATH
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target VSCode -OutputPath .\XiaomiPcManager.exe

# Any Microsoft Store / Start menu app
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target CustomAppId -AppId "OpenAI.Codex_2p2nqsd0c76g0!App" -OutputPath .\XiaomiPcManager.exe

# Any executable
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target CustomCommand -Command "C:\Windows\System32\notepad.exe" -OutputPath .\XiaomiPcManager.exe
```

## Replace Vendor Target

Run PowerShell as Administrator:

```powershell
Stop-Process -Name XiaomiPcManager -Force -ErrorAction SilentlyContinue

Rename-Item "C:\Program Files\MI\XiaomiPCManager\5.8.0.14\XiaomiPcManager.exe" `
  "XiaomiPcManager.original.exe" -Force

Copy-Item ".\XiaomiPcManager.exe" `
  "C:\Program Files\MI\XiaomiPCManager\5.8.0.14\XiaomiPcManager.exe" -Force
```

Press the OEM hotkey to validate.

## Restore

Run PowerShell as Administrator:

```powershell
Stop-Process -Name XiaomiPcManager -Force -ErrorAction SilentlyContinue

Copy-Item "C:\Program Files\MI\XiaomiPCManager\5.8.0.14\XiaomiPcManager.original.exe" `
  "C:\Program Files\MI\XiaomiPCManager\5.8.0.14\XiaomiPcManager.exe" -Force
```
