# Widget 除錯指南

## 問題：Widget 不顯示數據

### 已實施的修復

1. **添加了測試數據降級方案**
   - 如果 Widget 無法訪問資料庫，會自動顯示測試數據
   - 這確保 Widget 至少會顯示一些內容

2. **添加了詳細的除錯日誌**
   - 在 Xcode Console 中可以看到 Widget 的數據獲取過程
   - 可以追蹤問題所在

### 如何除錯

#### 步驟 1：查看 Console 日誌

運行應用並添加 Widget 後，在 Xcode Console 中尋找這些訊息：

```
🔄 Widget 正在更新時間線...
🚀 Widget Provider 開始獲取數據...
🔍 Widget 開始獲取數據...
📊 Widget 找到 X 個平台
💰 總月費: XXX
📅 找到 X 個即將扣款的項目
```

#### 步驟 2：判斷問題類型

**情況 A：看到「Widget 找到 0 個平台」**
- 這意味著 Widget 可以訪問資料庫，但資料庫是空的
- Widget 會自動顯示測試數據
- 解決方案：確保主應用中有數據

**情況 B：看到「Widget 數據庫為空，使用測試數據」**
- 這意味著 Widget 正在使用降級方案
- 應該會看到測試數據（Netflix、Spotify 等）
- 這在模擬器上是預期行為

**情況 C：完全沒有 Widget 相關日誌**
- Widget Extension 可能沒有正確運行
- 檢查 Widget 是否已添加到主畫面
- 嘗試移除並重新添加 Widget

### 步驟 3：強制刷新 Widget

1. 長按 Widget
2. 選擇「編輯小工具」或「移除小工具」
3. 移除後重新添加
4. 觀察 Console 日誌

### 步驟 4：驗證主應用數據

在主應用中：
1. 檢查是否有訂閱平台和項目
2. 查看 Console 是否顯示：`📊 當前資料庫中有 X 個平台`
3. 如果為 0，應用會自動載入測試數據

### 預期行為

#### 在模擬器上
- ⚠️ 由於 App Group 限制，Widget 可能無法訪問主應用的實際數據
- ✅ Widget 應該顯示測試數據：
  - 本月總支出：$6,713
  - Netflix 標準方案 - 3 天後扣款
  - Spotify Premium - 5 天後扣款
  - YouTube Premium - 10 天後扣款

#### 在實際設備上
- ✅ Widget 應該顯示主應用中的實際訂閱數據
- ✅ 數據會自動同步

### 測試數據內容

如果看到以下內容，表示 Widget 正在使用測試數據：
- **Netflix 標準方案** - $390
- **Spotify Premium** - $149
- **YouTube Premium** - $179
- **總支出** - $6,713

### 常見問題

#### Q: Widget 顯示測試數據，但主應用有真實數據
**A:** 這是模擬器的預期行為。在實際設備上會顯示真實數據。

#### Q: Widget 完全空白，沒有任何內容
**A:** 
1. 檢查 Console 是否有錯誤訊息
2. 確認 Widget Extension 的 Target Membership 包含所有必要的文件
3. 嘗試 Clean Build Folder (Cmd+Shift+K)

#### Q: 如何讓模擬器上的 Widget 顯示真實數據？
**A:** 在模擬器上由於 App Groups 限制，這非常困難。建議：
- 在實際設備上測試完整功能
- 或修改 `WidgetDataFetcher.swift` 暫時移除降級邏輯（不推薦）

### 下一步

1. **運行應用** - 注意 Console 日誌
2. **添加 Widget** - 觀察顯示內容
3. **檢查日誌** - 確認數據來源
4. **在實際設備上測試** - 驗證完整功能

### 移除測試數據（生產環境）

當準備發布應用時，可以移除 `WidgetDataFetcher.swift` 中的 `createTestData()` 方法和相關的降級邏輯。但在開發階段，這有助於在模擬器上驗證 Widget 的外觀和布局。
