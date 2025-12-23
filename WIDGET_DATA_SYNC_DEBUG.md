# Widget 資料不一致診斷指南

## 問題：Widget 顯示的資料與 App 內不一致

### 立即診斷步驟

#### 步驟 1：檢查 Console 輸出

1. **打開 Debug Area**
   - 按 `Command + Shift + Y`
   - 或點擊 Xcode 底部的 Debug 按鈕

2. **運行主 App，查看輸出**
   
   應該看到類似：
   ```
   ✅ 使用 App Group 共享容器: /path/to/group.../SubscriptionManager.sqlite
   ✅ 成功載入 ModelContainer
   📊 主應用當前資料庫中有 X 個平台
   💰 主應用總月費: XXXX
   ```

   **記錄這些資訊：**
   - 資料庫路徑
   - 平台數量
   - 總月費金額

3. **添加或重新整理 Widget，查看輸出**
   
   應該看到：
   ```
   🚀 Widget Provider 開始獲取數據...
   🔍 Widget 開始獲取數據...
   📊 Widget 找到 X 個平台
      - 平台: Netflix, 項目數: 2, 總額: 880
      - 平台: YouTube Premium, 項目數: 1, 總額: 179
      ...
   💰 總月費: XXXX
   📅 找到 X 個即將扣款的項目 (3天內)
   ```

   **記錄這些資訊：**
   - Widget 找到的平台數量
   - Widget 計算的總月費
   - 即將扣款項目數量

#### 步驟 2：比較數據

**主 App 與 Widget 的數據是否一致？**

| 項目 | 主 App | Widget | 一致？ |
|------|--------|--------|--------|
| 平台數量 | ___ | ___ | ⬜ |
| 總月費 | ___ | ___ | ⬜ |
| 資料庫路徑 | ___ | ___ | ⬜ |

### 常見問題及解決方案

#### 問題 A：資料庫路徑不同

**症狀：**
```
主應用: 📂 /path/A/SubscriptionManager.sqlite
Widget:  📂 /path/B/SubscriptionManager.sqlite
```

**原因：** 主 App 和 Widget 使用不同的資料庫檔案

**解決方案：**

1. **檢查 App Group 配置**
   
   a. 在 Xcode 中選擇主 App Target（`Subscription Manager`）
   
   b. 點擊 `Signing & Capabilities` 標籤
   
   c. 確認有 `App Groups` capability
   
   d. 確認 App Group ID 是：`group.com.Yueh.SubscriptionManager`
   
   e. 重複步驟 a-d 檢查 Widget Target（`SubscriptionWidgetExtension`）
   
   f. **兩個 Target 的 App Group ID 必須完全相同！**

2. **如果 App Groups 不存在**
   
   a. 點擊 `+ Capability` 按鈕
   
   b. 搜尋並添加 `App Groups`
   
   c. 點擊 `+` 按鈕
   
   d. 輸入：`group.com.Yueh.SubscriptionManager`
   
   e. 確認勾選這個 App Group

3. **清理並重新安裝**
   
   ```
   刪除模擬器上的 App → 清理建置（Cmd+Shift+K）→ 重新運行（Cmd+R）
   ```

#### 問題 B：平台數量不同

**症狀：**
```
主應用: 📊 15 個平台，總月費: 6713
Widget:  📊 0 個平台，總月費: 0
```

**原因 1：Widget 訪問空的資料庫**

**解決方案：**

1. **確認主 App 資料已載入**
   - 打開主 App
   - 查看主頁是否顯示訂閱項目
   - 檢查 Console 是否有測試資料載入訊息

2. **強制 Widget 更新**
   ```swift
   // 方法 1：在主 App 中執行（已實現）
   // 新增/編輯/刪除資料時會自動調用
   WidgetCenter.shared.reloadAllTimelines()
   
   // 方法 2：移除並重新添加 Widget
   在主畫面長按 Widget → 移除 Widget → 重新添加
   ```

3. **檢查資料是否真的存在**
   - 在主 App 中進入任何平台
   - 確認有訂閱項目
   - 回到主頁確認總金額顯示

**原因 2：資料庫權限問題**

**解決方案：**
```
重置模擬器：
Device → Erase All Content and Settings...
然後重新運行 App
```

#### 問題 C：總金額不同

**症狀：**
```
主應用: 💰 總月費: 6713
Widget:  💰 總月費: 5500
```

**原因：** 資料不同步或計算邏輯不一致

**解決方案：**

1. **檢查 Widget 抓到的平台詳情**
   
   在 Console 中查看：
   ```
   - 平台: Netflix, 項目數: 2, 總額: 880
   - 平台: YouTube Premium, 項目數: 1, 總額: 179
   ```
   
   手動加總確認金額

2. **確認主 App 的計算**
   
   在主 App 主頁查看：
   - 每月總支出：NT$ X,XXX
   - 點擊每個平台，確認項目和金額

3. **強制資料同步**
   
   a. 在主 App 中編輯任一訂閱項目
   
   b. 修改金額（例如改成 100，再改回原來的值）
   
   c. 儲存
   
   d. 檢查 Console：`🔄 已通知 Widget 重新整理`
   
   e. 等待 10-30 秒，查看 Widget 是否更新

#### 問題 D：Widget 完全不更新

**症狀：** 無論如何修改資料，Widget 都不變

**原因：** iOS 系統限制或快取問題

**解決方案：**

1. **立即方案**
   ```
   移除 Widget → 等待 5 秒 → 重新添加 Widget
   ```

2. **深度清理**
   ```
   a. 刪除 App（長按 App 圖示 → Remove App）
   b. 重啟模擬器（Device → Restart）
   c. 在 Xcode 清理建置（Command + Shift + K）
   d. 重新運行 App（Command + R）
   e. 重新添加 Widget
   ```

3. **檢查系統設定**
   ```
   模擬器 Settings → General → Background App Refresh
   確認已開啟
   ```

### 進階診斷

#### 手動檢查資料庫

1. **找到資料庫檔案**
   
   從 Console 複製路徑，例如：
   ```
   /Users/你的用戶名/Library/Developer/CoreSimulator/.../group.com.Yueh.SubscriptionManager/SubscriptionManager.sqlite
   ```

2. **使用 SQLite 工具查看**
   ```bash
   # 在終端機執行
   sqlite3 "/path/to/SubscriptionManager.sqlite"
   
   # 列出所有表格
   .tables
   
   # 查看平台數量
   SELECT COUNT(*) FROM Platform;
   
   # 查看所有平台
   SELECT * FROM Platform;
   
   # 離開
   .quit
   ```

#### 添加更多除錯訊息

如果需要更詳細的資訊，可以在程式碼中添加 print：

**在主 App 的 SubscriptionsView.swift 中：**
```swift
private var totalMonthlyExpense: Double {
    let total = platforms.reduce(0) { $0 + $1.totalAmount }
    print("🏠 主 App 計算總支出: \(total)")
    return total
}
```

**在 Widget 的 fetchData() 中添加更多細節：**
```swift
for platform in allPlatforms {
    if let items = platform.items {
        for item in items {
            print("   📋 \(item.name): NT$ \(item.price)")
        }
    }
}
```

### 完整測試流程

#### 完全重置測試

1. **清理環境**
   ```
   a. 刪除模擬器上的 App
   b. Device → Erase All Content and Settings...
   c. 重啟 Xcode
   ```

2. **重新建置**
   ```
   a. Command + Shift + K (Clean)
   b. Command + B (Build)
   c. Command + R (Run)
   ```

3. **確認資料載入**
   ```
   a. 查看 Console 輸出
   b. 確認顯示：
      ✅ 測試資料載入完成，現在有 15 個平台
      💰 主應用總月費: 6713
   ```

4. **確認主 App 顯示**
   ```
   a. 主頁應顯示：每月總支出 NT$ 6,713
   b. 向下滾動查看所有 15 個平台
   ```

5. **添加 Widget**
   ```
   a. 長按主畫面空白處
   b. 點擊 + 號
   c. 搜尋「訂閱管理」
   d. 添加小型 Widget
   ```

6. **確認 Widget 顯示**
   ```
   a. 應該顯示：本月總支出 NT$ 6,713
   b. 如果有即將扣款項目，會顯示在下方
   ```

7. **測試同步**
   ```
   a. 打開主 App
   b. 進入任一平台（例如 Netflix）
   c. 點擊「新增項目」
   d. 填寫：
      - 名稱：測試方案
      - 價格：100
      - 扣款日：明天
   e. 點擊「儲存」
   f. 查看 Console：🔄 已通知 Widget 重新整理
   g. 回到主畫面
   h. 等待 10-30 秒
   i. Widget 應該更新為：NT$ 6,813
   ```

### 成功標準

✅ **完全正常的狀態：**

1. Console 輸出：
   ```
   主應用: 📊 15 個平台，💰 總月費: 6713
   Widget:  📊 15 個平台，💰 總月費: 6713
   資料庫路徑完全相同
   ```

2. 主 App 顯示：
   ```
   每月總支出: NT$ 6,713
   15 個平台正確顯示
   ```

3. Widget 顯示：
   ```
   本月總支出: NT$ 6,713
   正確顯示即將扣款項目
   ```

4. 資料同步：
   ```
   修改資料 → Console 顯示通知 → Widget 在 30 秒內更新
   ```

### 仍然無法解決？

請提供以下資訊：

1. **Console 完整輸出**
   - 主 App 啟動時的輸出
   - Widget 更新時的輸出

2. **截圖**
   - 主 App 主頁（顯示總支出）
   - Widget 顯示
   - Xcode App Groups 設定（兩個 Target）

3. **版本資訊**
   - iOS 模擬器版本
   - Xcode 版本
   - macOS 版本

4. **具體數字**
   - 主 App 顯示的總支出
   - Widget 顯示的總支出
   - 主 App 的平台數量
   - Widget 的平台數量

有了這些資訊，我可以更精確地診斷問題！
