# OEM Hotkey Redirect 小工具介紹

`OEM Hotkey Redirect` 是一個用來「接管筆電廠商特殊快捷鍵」的小工具流程。

很多筆電上會有一些特殊按鍵，例如小米筆電上的「小米電腦管家 / 控制中心」快捷鍵。這些按鍵通常不是普通鍵盤事件，所以 PowerToys、AutoHotkey 或 Windows 快捷鍵設定常常抓不到。按下去之後，它們會直接交給廠商服務、EC/ACPI 韌體或預裝控制中心處理。

當原本的廠商軟體壞掉、閃退、被移除，或你只是想把那顆鍵改成啟動其他 App 時，這個工具就派上用場。

## 它解決什麼問題

以 Xiaomi Book Pro 14 為例：

- 小米熱鍵不是一般鍵盤事件，AutoHotkey 抓不到
- 熱鍵會啟動 `XiaomiPcManager.exe --open_controlcenter`
- 但小米電腦管家在這台 Windows 上會因 `Microsoft.ui.xaml.dll` 閃退
- 結果按鍵完全沒有可用功能

這個工具的做法是：

1. 找出熱鍵真正呼叫的廠商程式
2. 備份原本的 `.exe`
3. 放入一個同名的 shim/轉接器
4. 讓原本的熱鍵改成啟動你指定的 App，例如 Codex

換句話說，它不是強行改鍵盤，而是「接管 OEM 熱鍵原本要開的目標程式」。

## 適合用在什麼情況

適合：

- 筆電特殊熱鍵無法用 PowerToys 改
- AutoHotkey 抓不到某顆 OEM 快捷鍵
- 原廠控制中心閃退或無法啟動
- 想把原廠快捷鍵改成開 Codex、ChatGPT、Terminal、瀏覽器或其他 App
- 想保留底層驅動與服務，但替換掉壞掉的 UI 程式

不適合：

- 想修改 BIOS/EC 層面的 Fn Lock 行為
- 想改亮度、音量這類 Windows 已經處理好的標準媒體鍵
- 不知道原廠 hotkey 最終啟動哪個程式
- 不想用系統管理員權限修改 `C:\Program Files`

## 可以替換成哪些 App

目前 `New-HotkeyShim.ps1` 支援：

- Codex
- Claude Desktop
- VS Code / VS Code Insiders
- 任意 Microsoft Store / 開始功能表 AppID
- 任意 `.exe` 指令路徑

範例：

```powershell
# 開 Codex
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Codex -OutputPath .\XiaomiPcManager.exe

# 開 Claude Desktop，自動從開始功能表尋找
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target Claude -OutputPath .\XiaomiPcManager.exe

# 開 VS Code 或 VS Code Insiders
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target VSCode -OutputPath .\XiaomiPcManager.exe

# 開自訂 AppID
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target CustomAppId -AppId "OpenAI.Codex_2p2nqsd0c76g0!App" -OutputPath .\XiaomiPcManager.exe

# 開任意 exe
powershell -ExecutionPolicy Bypass -File .\scripts\New-HotkeyShim.ps1 -Target CustomCommand -Command "C:\Windows\System32\notepad.exe" -OutputPath .\XiaomiPcManager.exe
```

## 工具內容

這個資料夾包含：

- `SKILL.md`  
  給 Codex 使用的技能說明。之後遇到類似 OEM 熱鍵問題，可以照同一套流程診斷與處理。

- `scripts/Capture-Key.ps1`  
  用來測試某顆鍵是不是一般鍵盤事件。如果普通鍵抓得到、OEM 鍵抓不到，就代表它可能是廠商服務或 EC/ACPI 處理。

- `scripts/New-HotkeyShim.ps1`  
  用來產生一個小型 Windows `.exe` 轉接器。這個 exe 會啟動指定的 Microsoft Store App ID。

- `README.md`  
  開源專案用的操作說明，包含產生 shim、替換原廠 exe、還原原廠 exe 的命令。

## 工作原理

Windows 上有些 App，尤其是 Microsoft Store App，可以透過 AppID 啟動，例如：

```powershell
explorer.exe shell:AppsFolder\OpenAI.Codex_2p2nqsd0c76g0!App
```

`New-HotkeyShim.ps1` 會產生一個很小的 exe，內容就是執行這個啟動動作。

如果 OEM hotkey 原本固定呼叫：

```text
C:\Program Files\MI\XiaomiPCManager\5.8.0.14\XiaomiPcManager.exe --open_controlcenter
```

那就把原本的 `XiaomiPcManager.exe` 備份，然後用 shim 替換同名檔案。之後按下 OEM hotkey 時，廠商服務仍然以為自己在啟動小米管家，但實際上會開啟你指定的 App。

## 安全與還原

這個工具不會修改驅動，也不需要刪除廠商服務。

但它會替換 `C:\Program Files` 裡的原廠 exe，所以務必先備份：

```powershell
Rename-Item "C:\Program Files\MI\XiaomiPCManager\5.8.0.14\XiaomiPcManager.exe" `
  "XiaomiPcManager.original.exe" -Force
```

要還原時，把備份檔複製回去即可：

```powershell
Copy-Item "C:\Program Files\MI\XiaomiPCManager\5.8.0.14\XiaomiPcManager.original.exe" `
  "C:\Program Files\MI\XiaomiPCManager\5.8.0.14\XiaomiPcManager.exe" -Force
```

如果之後重新安裝或更新原廠控制中心，shim 可能會被覆蓋，需要重新套用。

## 實際案例

在 Xiaomi Book Pro 14 上，原本小米電腦管家 `5.8.0.57` 和 `5.8.0.14` 都會在啟動控制中心時閃退：

```text
XiaomiPcManager.exe
Microsoft.ui.xaml.dll
0xc000027b
COMException 0x80073B01
```

經過檢查後確認：

- 音效、麥克風、Wi-Fi、藍牙與 Xiaomi IoT 驅動正常
- 小型鍵盤 hook 抓不到小米 hotkey
- 小米 log 顯示 hotkey 仍呼叫 `--open_controlcenter`
- 替換 `XiaomiPcManager.exe` 後，小米 hotkey 成功改成啟動 Codex

這就是本工具的原型案例。
