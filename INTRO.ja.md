# OEM Hotkey Redirect

`OEM Hotkey Redirect` は、通常のキーマップ変更ツールでは検出できないノート PC メーカー独自のホットキーを、別のアプリ起動に差し替えるための小さなツールです。

一部の特殊キーは通常のキーボードイベントではなく、ファームウェア、ACPI/EC、またはメーカー製サービスによって処理されます。Xiaomi Book Pro 14 では、Xiaomi ホットキーが `XiaomiPcManager.exe --open_controlcenter` を起動していましたが、PC Manager がクラッシュしていました。この起動先を小さな shim に置き換えることで、同じキーで Codex を起動できました。

## 起動できる対象

- Codex
- Claude Desktop
- VS Code / VS Code Insiders
- 任意の Start menu / Microsoft Store AppID
- 任意の exe パス

## 基本的な使い方

キーが通常のキーボードイベントとして見えるか確認します。

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Capture-Key.ps1
```

shim を作成します。

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Codex -OutputPath .\XiaomiPcManager.exe
```

他の対象:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Claude -OutputPath .\XiaomiPcManager.exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target VSCode -OutputPath .\XiaomiPcManager.exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target CustomCommand -Command "C:\Windows\System32\notepad.exe" -OutputPath .\XiaomiPcManager.exe
```

メーカー製 exe を置き換える場合は、管理者権限の PowerShell で実行し、必ず元の exe をバックアップしてください。

