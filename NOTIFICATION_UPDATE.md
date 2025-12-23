# 通知功能更新說明

## 📱 更新內容

### 新功能：雙重通知提醒

原本只在扣款前 3 天發送一次通知，現在改為：
- ✅ **扣款前 3 天**：第一次提醒
- ✅ **扣款前 1 天**：第二次提醒

## 🔔 通知詳細資訊

### 扣款前 3 天通知

**標題**：訂閱扣款提醒  
**內容**：您的 [平台名稱] - [訂閱名稱] 訂閱即將在 3 天後扣款囉！  
**發送時間**：扣款日前 3 天的上午 10:00

**用途**：提前 3 天提醒，讓使用者有充足時間評估是否繼續訂閱

### 扣款前 1 天通知

**標題**：訂閱扣款提醒  
**內容**：您的 [平台名稱] - [訂閱名稱] 訂閱明天就要扣款了！  
**發送時間**：扣款日前 1 天的上午 10:00

**用途**：最後提醒，確保使用者不會錯過扣款

## 🛠️ 技術實現

### 修改的檔案

- `Subscription Manager/Helpers/NotificationManager.swift`

### 主要變更

#### 1. scheduleNotification(for:) 方法

**修改前**：
```swift
// 只排程一個通知（扣款前 3 天）
let identifier = item.persistentModelID.hashValue.description
// 單一通知設定...
```

**修改後**：
```swift
// 排程兩個通知：扣款前 3 天和前 1 天
let notificationSchedules = [
    (daysBeforeBilling: 3, identifier: "\(baseIdentifier)-3days", message: "..."),
    (daysBeforeBilling: 1, identifier: "\(baseIdentifier)-1day", message: "...")
]
// 迴圈處理兩個通知...
```

**改進點**：
- 使用陣列儲存不同時間點的通知設定
- 每個通知有獨立的 identifier（加上 `-3days` 和 `-1day` 後綴）
- 使用 for 迴圈統一處理，程式碼更簡潔
- 固定通知發送時間為上午 10:00，更加一致和可預測

#### 2. cancelNotification(for:) 方法

**修改前**：
```swift
// 只取消一個通知
let identifier = item.persistentModelID.hashValue.description
UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
```

**修改後**：
```swift
// 取消兩個通知
let identifiers = [
    "\(baseIdentifier)-3days",
    "\(baseIdentifier)-1day"
]
UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
```

**改進點**：
- 同時取消兩個通知，確保刪除訂閱時不會有遺留的通知

## 📊 通知排程邏輯

### 智能跳過機制

如果通知時間已經過期（例如扣款日只剩 2 天，3 天前的通知時間已過），系統會：
- 自動跳過已過期的通知
- 只排程尚未過期的通知
- 在 Console 顯示：`⚠️ 扣款前 X 天的通知時間已過，跳過排程`

### 範例情境

#### 情境 1：新增訂閱，扣款日為 10 天後
- ✅ 排程扣款前 3 天通知（7 天後的 10:00）
- ✅ 排程扣款前 1 天通知（9 天後的 10:00）
- 結果：兩個通知都會被排程

#### 情境 2：新增訂閱，扣款日為 2 天後
- ⚠️ 跳過扣款前 3 天通知（時間已過）
- ✅ 排程扣款前 1 天通知（1 天後的 10:00）
- 結果：只有 1 天前的通知會被排程

#### 情境 3：編輯訂閱，修改扣款日
- 🗑️ 自動取消舊的兩個通知
- ✅ 根據新的扣款日重新排程通知

## 🔍 測試方式

### 方法 1：快速測試（立即收到通知）

1. **在模擬器中測試**
   ```
   a. 新增一個訂閱項目
   b. 設定扣款日為「今天 + 4 天」
   c. 儲存
   ```

2. **修改系統時間**
   ```
   模擬器 → Settings → General → Date & Time
   關閉「Set Automatically」
   手動調整到「今天 + 1 天」
   ```

3. **等待通知**
   ```
   幾秒鐘後應該收到「扣款前 3 天」的通知
   ```

4. **繼續測試第二個通知**
   ```
   手動調整時間到「今天 + 3 天」
   幾秒鐘後應該收到「扣款前 1 天」的通知
   ```

### 方法 2：正常測試（實際時間）

1. **設定扣款日**
   ```
   新增訂閱 → 設定扣款日為「今天 + 4 天」
   ```

2. **等待 1 天**
   ```
   明天上午 10:00 會收到「扣款前 3 天」通知
   ```

3. **再等待 2 天**
   ```
   後天上午 10:00 會收到「扣款前 1 天」通知
   ```

### 檢查已排程的通知

在 Console 中查看排程確認訊息：
```
✅ 成功為 Netflix 標準方案 排程扣款前 3 天通知，將在 2025-12-24 10:00 觸發
✅ 成功為 Netflix 標準方案 排程扣款前 1 天通知，將在 2025-12-26 10:00 觸發
```

## 🎯 使用者體驗

### 通知流程

```
第 1 天: 訂閱 Netflix 標準方案，扣款日為每月 27 號
        ↓
第 24 號 10:00: 📱 收到通知「即將在 3 天後扣款」
        ↓
        點擊通知 → 打開 App → 查看訂閱詳情
        ↓
        決定是否繼續訂閱
        ↓
第 26 號 10:00: 📱 再次收到通知「明天就要扣款了」
        ↓
        最後確認，避免忘記
        ↓
第 27 號: 💳 扣款
```

### 優勢

1. **雙重保險**
   - 第一次通知（3 天前）：充足的反應時間
   - 第二次通知（1 天前）：最後確認機會

2. **統一時間**
   - 所有通知都在上午 10:00 發送
   - 避免打擾使用者休息

3. **清楚的訊息**
   - 明確標示還有幾天扣款
   - 包含平台和訂閱名稱

4. **智能處理**
   - 自動跳過已過期的通知
   - 編輯訂閱時自動更新通知

## 📋 Console 輸出範例

### 成功排程

```
✅ 成功為 Netflix 標準方案 排程扣款前 3 天通知，將在 2025-12-24 10:00:00 +0000 觸發
✅ 成功為 Netflix 標準方案 排程扣款前 1 天通知，將在 2025-12-26 10:00:00 +0000 觸發
```

### 部分跳過

```
⚠️ 扣款前 3 天的通知時間已過，跳過排程
✅ 成功為 Spotify Premium 排程扣款前 1 天通知，將在 2025-12-22 10:00:00 +0000 觸發
```

### 取消通知

```
🗑️ 已為 YouTube Premium 取消所有排程通知
```

### 重新排程

```
🔄 已清除所有舊的排程通知，準備重新排程...
🔍 找到 15 個訂閱項目，開始為其排程通知...
✅ 成功為 Netflix 標準方案 排程扣款前 3 天通知...
✅ 成功為 Netflix 標準方案 排程扣款前 1 天通知...
...（更多訂閱）
```

## ⚙️ 技術細節

### 通知 Identifier 格式

```swift
// 扣款前 3 天通知
"\(item.persistentModelID.hashValue)-3days"

// 扣款前 1 天通知
"\(item.persistentModelID.hashValue)-1day"
```

**優點**：
- 每個訂閱項目有唯一的基礎 ID
- 不同時間點的通知有不同的後綴
- 便於管理和取消特定通知

### 時間計算

```swift
// 計算通知日期
let notificationDate = Calendar.current.date(
    byAdding: .day, 
    value: -daysBeforeBilling, 
    to: item.nextBillingDate
)

// 設定發送時間為 10:00
var components = Calendar.current.dateComponents([.year, .month, .day], from: notificationDate)
components.hour = 10
components.minute = 0
```

### 觸發器設定

```swift
let trigger = UNCalendarNotificationTrigger(
    dateMatching: components, 
    repeats: false
)
```

**repeats: false** 表示通知只發送一次，不會重複。

## 🔄 自動更新機制

### 何時重新排程通知？

1. **App 啟動時**
   - 在 `Subscription_ManagerApp.swift` 中調用
   - 確保所有通知都是最新的

2. **新增訂閱項目時**
   - 在 `AddSubscriptionItemView` 儲存後調用
   - 立即為新訂閱排程通知

3. **編輯訂閱項目時**
   - 在 `EditSubscriptionItemView` 儲存後調用
   - 更新扣款日後重新排程

4. **刪除訂閱項目時**
   - 在 `PlatformDetailView` 刪除時調用
   - 清除該訂閱的所有通知

## 🎉 功能完成

現在您的訂閱管理 App 具備完整的雙重通知提醒功能：
- ✅ 扣款前 3 天提醒
- ✅ 扣款前 1 天提醒
- ✅ 統一在上午 10:00 發送
- ✅ 智能跳過已過期的通知
- ✅ 自動管理通知生命週期
- ✅ 清楚的 Console 除錯訊息

使用者現在有雙重保險，不會錯過任何扣款提醒！📱🔔
