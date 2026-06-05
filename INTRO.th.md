# OEM Hotkey Redirect

`OEM Hotkey Redirect` คือชุดสคริปต์เล็ก ๆ สำหรับเปลี่ยนปุ่มลัดพิเศษของโน้ตบุ๊กที่โปรแกรม remap ทั่วไปมองไม่เห็น ให้ไปเปิดแอปที่คุณต้องการแทน

ปุ่มพิเศษบางปุ่มไม่ได้ส่งเป็น keyboard event ปกติ แต่ถูกจัดการโดย firmware, ACPI/EC หรือ service ของผู้ผลิตเครื่อง ตัวอย่างบน Xiaomi Book Pro 14 คือปุ่ม Xiaomi เรียก `XiaomiPcManager.exe --open_controlcenter` แต่ Xiaomi PC Manager เปิดแล้ว crash เราจึงแทนที่เป้าหมายเดิมด้วย shim ขนาดเล็กเพื่อให้ปุ่มเดิมเปิด Codex ได้

## เปิดอะไรได้บ้าง

- Codex
- Claude Desktop
- VS Code / VS Code Insiders
- AppID จาก Start menu / Microsoft Store
- ไฟล์ exe ใด ๆ

## วิธีใช้พื้นฐาน

ตรวจว่าปุ่มถูกมองเห็นเป็น keyboard event หรือไม่:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Capture-Key.ps1
```

สร้าง shim:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Codex -OutputPath .\XiaomiPcManager.exe
```

เป้าหมายอื่น:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Claude -OutputPath .\XiaomiPcManager.exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target VSCode -OutputPath .\XiaomiPcManager.exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target CustomCommand -Command "C:\Windows\System32\notepad.exe" -OutputPath .\XiaomiPcManager.exe
```

หากต้องแทนที่ไฟล์ใน `C:\Program Files` ให้เปิด PowerShell แบบ Administrator และสำรองไฟล์ exe เดิมก่อนเสมอ

