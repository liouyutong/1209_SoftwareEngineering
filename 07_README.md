# 白鵝(buyer)動漫周邊交易平台

本目錄是依課程 Mode A（React Native + PHP 8 + MariaDB）新建的實作目錄；未修改或覆寫任何原始檔案。

## 結構

- `05_mobile_app/`：Expo React Native App
- `06_backend_web/`：Apache/PHP REST API 與網頁前後台，含商品圖片上傳、商品上架／下架、個人庫存及客服功能
- `03_database_dump.sql`：資料表、索引與測試資料，包含三位可買可賣的一般使用者
- `09_support_requests.sql`：客服案件資料表遷移，既有與全新資料庫都需執行
- `10_product_delisting.sql`：商品下架狀態遷移，既有資料庫需執行
- `11_product_images.sql`：商品圖片欄位遷移，既有資料庫需執行
- `02_api_doc.md`：RESTful API 文件

操作步驟、測試帳號與目前功能進度請參考 [`08_操作說明.md`](./08_操作說明.md)。

一般使用者同時具備買家與賣家功能。刊登商品的 `seller_id` 與 `stock_quantity` 是庫存的唯一資料來源；訂單成立時會扣減該數量，商品頁與個人庫存頁讀取相同數值。系統管理員帳號另計。

## 帳號安全

資料庫匯入後請自行建立或重設測試帳號密碼。請勿在公開環境使用預設帳號，並勿將 `db.ini` 或任何真實密碼、權杖金鑰提交至版本庫。

## 本機啟用

1. 安裝 XAMPP、啟動 Apache 與 MariaDB。
2. 將 `06_backend_web/` 複製或對應到 XAMPP `htdocs/第3組_白鵝交易平台/06_backend_web/`。
3. 匯入 `03_database_dump.sql`。
4. 匯入 `09_support_requests.sql`，建立客服案件資料表。
5. 匯入 `10_product_delisting.sql`，為既有資料庫加入商品下架狀態。
6. 匯入 `11_product_images.sql`，為既有商品加入選填圖片欄位。
7. 確認 Apache 對 `06_backend_web/uploads/` 有寫入權限，讓商品圖片可儲存。
8. 修改 `06_backend_web/db.ini` 的資料庫帳密；繳交時使用 `db.ini.example`，不要包含雲端真實密碼。
9. 開啟 `http://localhost/第3組_白鵝交易平台/06_backend_web/login.html`。
10. 管理員會導向 `admin.html`，一般會員導向 `index.html`。

## Expo 啟用

```powershell
cd 05_mobile_app
npm install
npx expo start
```

在 App 登入頁填入可從手機連線的公開或區域網路 API URL，例如：

```text
http://107.22.16.147/第3組_白鵝交易平台/06_backend_web/api.php
```

API URL 使用 AsyncStorage 保存，不需重新打包即可修改。
