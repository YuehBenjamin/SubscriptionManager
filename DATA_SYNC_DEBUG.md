# 數據不一致問題除錯步驟

## 問題：主應用和 Widget 顯示的數據不一致

### 可能的原因

1. **模擬器上的 App Group 限制**
   - Widget 無法訪問主應用的數據庫
   - Widget 使用測試數據，主應用使用真實數據

2. **數據未同步**
   - 主應用和 Widget 使用不同的數據庫實例
   - 需要手動刷新 Widget

3. **快取問題**
   - Widget 顯示的是舊數據
   - 需要強制重新載入

## 除錯步驟

### 步驟 1：查看 Console 日誌

運行應用後，在 Xcode Console 中查找以下信息：

#### 主應用的日誌：
```
📊 主應用當前資料庫中有 X 個平台
💰 主應用總月費: $XXX
📅 主應用即將扣款項目數: X
⏰ 主應用下個扣款: XXX - X 天後, 金額: $XXX
```

#### Widget 的日誌：
```
🔍 Widget 開始獲取數據...
📊 Widget 成功找到 X 個平台
💰 總月費: $XXX
📅 找到 X 個即將扣款的項目
⏰ 下個扣款: XXX - X 天後, 金額: $XXX
```

### 步驟 2：比較數據

#### 情況 A：兩者數據相同
✅ **正常情況** - App Group 運作正常，數據已同步

#### 情況 B：Widget 顯示測試數據
```
Widget 日誌顯示：
⚠️ Widget 數據庫為空，使用測試數據
🧪 返回測試數據: 總支出 6713.0, 3 個測試項目
```

**原因**：模擬器上 App Group 無法正常運作
**解決方案**：
1. 在實際 iOS 設備上測試
2. 或接受在模擬器上 Widget 顯示測試數據

#### 情況 C：Widget 找到 0 個平台
```
Widget 日誌顯示：
📊 Widget 成功找到 0 個平台
⚠️ Widget 數據庫為空，使用測試數據
```

但主應用顯示有數據：
```
📊 主應用當前資料庫中有 5 個平台
```

**原因**：Widget 訪問的是不同的數據庫
**解決方案**：
1. 檢查 App Group 配置
2. 確保主應用和 Widget 都配置了相同的 App Group ID
3. 在實際設備上測試

### 步驟 3：強制刷新 Widget

1. 長按 Widget
2. 選擇「移除小工具」
3. 重新添加 Widget
4. 觀察 Console 的新日誌

### 步驟 4：驗證數據庫路徑

檢查 Console 中 SharedModelContainer 的日誌：

#### App Group 運作正常：
```
✅ 使用 App Group 共享容器: /path/to/group.com.Yueh.SubscriptionManager/SubscriptionManager.sqlite
```

#### App Group 未運作（模擬器）：
```
⚠️ 無法找到 App Group 容器，使用預設存儲位置
```

## 解決方案

### 方案 1：在實際設備上測試（推薦）

這是確保 Widget 和主應用數據同步的唯一可靠方式。

**步驟**：
1. 連接 iPhone 或 iPad
2. 在 Xcode 中選擇實際設備
3. 運行應用
4. 添加 Widget
5. 驗證數據一致性

### 方案 2：接受模擬器限制

在模擬器上：
- ✅ 主應用顯示真實數據
- ⚠️ Widget 顯示測試數據（用於預覽外觀）
- ℹ️ 這是預期行為

### 方案 3：臨時移除測試數據降級（不推薦）

如果您想在模擬器上強制 Widget 嘗試讀取數據（可能失敗），可以修改 `WidgetDataFetcher.swift`：

```swift
// 注釋掉這些行：
// if allPlatforms.isEmpty {
//     print("⚠️ Widget 數據庫為空，使用測試數據")
//     return createTestData()
// }
```

**警告**：這可能導致 Widget 顯示空白內容。

## 預期結果

### 在模擬器上
- 主應用：顯示真實數據（如果有添加訂閱）
- Widget：顯示測試數據（Netflix、Spotify 等）
- **這是正常的**

### 在實際設備上（配置 App Groups 後）
- 主應用：顯示真實數據
- Widget：顯示相同的真實數據
- **完全同步**

## 檢查清單

- [ ] 查看 Console 中主應用的數據摘要
- [ ] 查看 Console 中 Widget 的數據摘要
- [ ] 比較兩者的數據是否一致
- [ ] 確認是在模擬器還是實際設備上測試
- [ ] 如在實際設備上，檢查 App Groups 配置
- [ ] 嘗試強制刷新 Widget

## 下一步

1. **運行應用並查看 Console**
2. **記錄主應用和 Widget 的數據**
3. **如果在模擬器上且數據不一致** - 這是預期行為
4. **如果在實際設備上且數據不一致** - 檢查 App Groups 配置

如果您能提供 Console 日誌，我可以幫您診斷具體問題！
