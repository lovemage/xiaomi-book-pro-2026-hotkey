---
name: oem-hotkey-redirect
description: Diagnose and redirect Windows OEM laptop hotkeys that are handled by vendor services rather than normal keyboard events, especially Xiaomi PC Manager / OSD hotkeys. Use when a user wants to remap a vendor hotkey, replace a broken OEM control center action, or create an executable shim that launches another app.
---

# OEM Hotkey Redirect

Use this skill when a Windows laptop vendor hotkey cannot be remapped with normal tools because it is handled by an OEM service, EC/ACPI event, or vendor control center.

## Workflow

1. Identify whether the key is a normal keyboard event.
   - Use PowerToys, AutoHotkey, or a low-level keyboard hook.
   - If normal keys are captured but the OEM key is not, assume EC/ACPI/vendor-service handling.

2. Find the vendor target.
   - Check vendor logs under `C:\ProgramData`.
   - Check Event Viewer Application logs.
   - Search registry keys under `HKCU:\Software\<Vendor>` and `HKLM:\Software\<Vendor>`.
   - For Xiaomi, inspect:
     - `C:\ProgramData\MI\XiaomiPcManager\Log\XiaomiPcManager_Log.txt`
     - `C:\ProgramData\MI\MiDeviceService\log\MiDeviceService_log.txt`
     - `HKCU:\Software\MI\XiaomiPCManager`
     - `HKLM:\Software\MI\AIService\Action\XiaomiPCManager`

3. Prefer non-destructive redirection.
   - Try changing user-level registry paths first.
   - If logs show the service still launches a hardcoded exe path, use an executable shim.

4. Create an executable shim.
   - Preserve the original vendor exe as `*.original.exe`.
   - Replace the vendor exe with a small launcher exe that opens the desired app.
   - For Microsoft Store apps, launch with:
     - `explorer.exe shell:AppsFolder\<AppID>`
   - Find AppIDs with:
     - `Get-StartApps | Where-Object { $_.Name -match '<app name>' }`

5. Validate.
   - Run the shim manually.
   - Press the OEM hotkey.
   - Re-check vendor logs and running processes.

## Xiaomi Notes

For Xiaomi PC Manager hotkey failures:

- `--open_controlcenter` in `XiaomiPcManager_Log.txt` means the OEM service is launching PC Manager directly.
- `OSD is not running` or `OSDMonitor Not Find OSD app_path` means Xiaomi services are present but the OSD/control-center target is missing or broken.
- `Microsoft.ui.xaml.dll`, `0xc000027b`, or `COMException 0x80073B01` usually means Xiaomi PC Manager UI is crashing in WinUI/XAML. If the user's goal is only to reuse the hotkey, do not keep trying to fix the UI; redirect the hardcoded target.

## Safety

- Do not delete OEM services or drivers when the goal is hotkey redirection.
- Always back up the original exe before replacement.
- Reinstalling the OEM control center may overwrite the shim.
- Replacing files in `C:\Program Files` requires an elevated terminal.

