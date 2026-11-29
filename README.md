# 餐飲點餐 POS

以店內平板點餐為情境的 POS 專案，提供 Flutter 單機 App 與瀏覽器版本。涵蓋菜單管理、購物車、每日單號及出單流程。

## 版本與技術

| 版本 | 技術 | 資料儲存 | 列印方式 |
| --- | --- | --- | --- |
| Flutter App | Dart、Flutter、sqflite、path | 裝置本機 SQLite | TCP Socket 傳送 ESC/POS 圖片列印指令 |
| Web 版 | HTML、CSS、JavaScript、Node.js 內建 HTTP 模組 | 菜單與設定使用瀏覽器 localStorage；共用單號由伺服器 JSON 檔保存 | 瀏覽器列印 |

Flutter App 目前版本為 **1.0.13+15**，儲存庫包含 iOS 平台專案；Android 平台目錄尚未納入此儲存庫。

## Flutter App 功能

- **點餐與購物車**：依類別瀏覽商品、加入購物車、調整數量、計算總金額及確認清空。
- **本機菜單管理**：新增、修改與刪除類別及商品，支援商品拖曳排序。
- **每日單號**：以 SQLite 交易產生單號，格式為 YYMMDD 加至少四位流水號，例如 2611290001，每日重新起算。
- **出單機連線**：設定 IP 與 Port，提供連線測試，預設 Port 為 9100。
- **中文小票列印**：將小票繪製為 576 點寬的圖片，透過 ESC/POS 指令送出，包含單號、品項、數量、價格與列印時間，並送出切紙指令。
- **列印版面設定**：調整字型、品項與價格字級、行距、上下留白，以及價格換行、同列或隱藏。
- **點餐畫面設定**：調整商品按鈕大小、欄數、字級、間距、價格顯示、類別按鈕高度與字級、購物車大小及整體配色。
- **平板版面**：依畫面寬度切換導覽與購物車配置。

菜單、設定與每日單號保存在裝置本機。已移除 Google Sheet 菜單下載、回寫及手動同步功能，啟動與編輯菜單不需連線至外部服務。不同裝置的 Flutter App 各自管理資料與單號。

## 執行 Flutter App

先安裝 Flutter SDK；iOS 執行與打包需要 macOS、Xcode 與適當的簽署設定。

```bash
cd ipad_pos_app
flutter pub get
flutter run
```

iPad 簽署與打包細節請參閱 [Mac 打包步驟](ipad_pos_app/MAC_BUILD_STEPS.md)。原始碼中另附 [Codemagic 設定](codemagic.yaml)，可在設定簽署環境變數後進行 iOS 測試、建置及上傳流程。

## 執行 Web 版

安裝 Node.js 後，在儲存庫根目錄執行，無需額外 npm 套件：

```powershell
node server.js
```

瀏覽器開啟以下網址：

[http://127.0.0.1:4173](http://127.0.0.1:4173)

平板與電腦連接相同區域網路後，也可使用終端機顯示的區網網址。

詳細操作請參閱 [電腦主機部署步驟](PC_HOSTED_STEPS.md)。

Web 版提供類別與商品管理、購物車及列印預覽。多台裝置連至同一個伺服器時，可透過 API 共用每日單號；菜單與設定仍各自儲存在瀏覽器，不會跨裝置同步。電腦主機必須持續開啟。Web 版列印使用瀏覽器列印流程，尚未實作 TCP 出單機橋接。

## 專案結構

```text
.
├── ipad_pos_app/
│   ├── lib/main.dart             # Flutter 介面、SQLite 與出單機列印
│   ├── test/                     # 小票格式、本機菜單與每日單號測試
│   ├── ios/                      # iOS 平台與簽署專案
│   └── pubspec.yaml              # Flutter 套件與版本
├── index.html                    # Web 介面
├── app.js                        # Web 點餐與本機狀態管理
├── styles.css                    # Web 樣式
├── server.js                     # 靜態檔案服務與共用單號 API
├── codemagic.yaml                # iOS CI 建置設定
└── tools/                        # 圖示與 App Store 截圖產生工具
```

## 測試與檢查

在 Flutter 專案目錄執行：

```bash
flutter test
flutter analyze
```

目前包含 3 項測試，涵蓋小票文字格式、本機商品修改與排序在資料庫重新開啟後仍保留，以及每日單號遞增與跨日重設。靜態檢查目前有 6 項既有提示，涉及條件式括號與 Flutter 表單欄位的棄用屬性。

## 使用限制

- 實體列印需要可透過區網連線的相容 ESC/POS 出單機，紙寬設計為 80mm／576 點；實際效果需在目標機型驗證。
- Flutter App 的本機資料不會自動備份或跨裝置同步。
- Web 版定位為店內區網原型，尚未實作使用者登入、權限管理或 HTTPS 部署。
