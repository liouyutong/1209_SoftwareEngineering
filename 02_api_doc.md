# 白鵝(buyer) RESTful API

|方法|路徑|說明|
|---|---|---|
|POST|`/users?action=login`|登入並取得 Bearer Token|
|POST|`/users?action=logout`|登出並加入權杖黑名單|
|POST|`/users`|會員註冊|
|GET|`/users`|取得目前登入者|
|GET|`/series`|取得動漫作品|
|GET|`/characters?series_id=1`|取得角色|
|GET|`/products?limit=20&offset=0`|商品分頁|
|GET|`/products/{id}`|商品詳情|
|POST|`/products`|刊登商品|
|GET/POST/PUT/DELETE|`/cart`|購物車查詢、新增、更新、刪除|
|GET/POST|`/orders`|訂單查詢與建立|
|POST|`/payments`|建立付款紀錄|
|GET|`/inventory`|取得目前登入者刊登商品及即時庫存數量|
|GET|`/seller-orders`|取得目前登入者刊登商品所對應的買家訂單與明細|
|GET/POST/PUT/DELETE|`/wishes`|許願池查詢、發布、狀態更新、刪除自己的留言（`?wish_id=1`）|
|POST|`/support-requests`|會員提交客服需求（姓名、電話、Email 選填、主旨、問題描述）|
|POST|`/reviews`|新增評價|
|GET/POST|`/messages?room_id=1`|2秒輪詢與傳送訊息|
|GET/PUT|`/staff-users`|管理員會員與停用管理|
|GET|`/staff-support-requests`|管理員查看所有客服案件|

`POST /support-requests` 需要會員登入，必填欄位為 `contact_name`、`contact_phone`、`subject`、`description`，`contact_email` 可留空。`GET /staff-support-requests` 僅限管理員；案件依提交時間由新到舊排列。

`POST /users` 可建立一般會員，需提供 `username`、`email`、`password` 和 `password_confirmation`；密碼至少 6 個字元，且兩個密碼欄位必須相同。成功回應 `201`，重複 Email 回應 `409`。

需要登入的端點須附：

```http
Authorization: Bearer <token>
X-Auth-Token: <token>
```

常用回應：`200` 成功、`201` 建立成功、`400` 資料錯誤、`401` 未登入或權杖失效、`403` 權限不足、`404` 資源不存在、`409` 重複註冊。
