# OEM Hotkey Redirect

`OEM Hotkey Redirect` là một bộ script nhỏ để chuyển hướng các phím nóng đặc biệt của laptop mà các công cụ remap thông thường không bắt được.

Một số phím đặc biệt không gửi keyboard event bình thường. Chúng được xử lý bởi firmware, ACPI/EC hoặc service của hãng. Trên Xiaomi Book Pro 14, phím Xiaomi gọi `XiaomiPcManager.exe --open_controlcenter`, nhưng Xiaomi PC Manager bị crash. Khi thay mục tiêu đó bằng một shim nhỏ, phím này có thể mở Codex.

## Có thể mở gì

- Codex
- Claude Desktop
- VS Code / VS Code Insiders
- AppID từ Start menu / Microsoft Store
- Bất kỳ file exe nào

## Cách dùng cơ bản

Kiểm tra phím có xuất hiện như keyboard event bình thường không:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Capture-Key.ps1
```

Tạo shim:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Codex -OutputPath .\XiaomiPcManager.exe
```

Các mục tiêu khác:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Claude -OutputPath .\XiaomiPcManager.exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target VSCode -OutputPath .\XiaomiPcManager.exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target CustomCommand -Command "C:\Windows\System32\notepad.exe" -OutputPath .\XiaomiPcManager.exe
```

Nếu cần thay file trong `C:\Program Files`, hãy mở PowerShell bằng quyền Administrator và luôn sao lưu file exe gốc trước.

