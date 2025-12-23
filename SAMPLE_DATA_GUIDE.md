# 測試資料說明文件

## 📊 測試資料概覽

App 會在**第一次啟動時**自動載入測試資料，之後會保留使用者的操作，不會每次都重置。

## 🔄 資料載入邏輯

### ✅ 正常使用模式（目前設定）

- **第一次啟動**：自動載入測試資料（資料庫為空時）
- **之後啟動**：保留使用者的所有操作
- **好處**：開發和測試時可以正常使用 App，不會被重置

### 📱 何時會看到測試資料

1. **第一次安裝並啟動 App** ✅
2. **刪除 App 後重新安裝** ✅
3. **清除模擬器資料後啟動** ✅

### 💡 如何重置資料（用於 Demo）

**方法 1：刪除 App 重新安裝**
1. 在模擬器中長按 App 圖示
2. 選擇「移除 App」
3. 在 Xcode 中重新運行 App
4. ✅ 會自動載入測試資料

**方法 2：Reset 模擬器**
1. 模擬器選單：Device → Erase All Content and Settings...
2. 在 Xcode 中重新運行 App
3. ✅ 會自動載入測試資料

**方法 3：使用程式碼強制重置（進階）**
如果需要，可以在 `Subscription_ManagerApp.swift` 中臨時改為：
```swift
// 臨時改為強制重置（Demo 前使用）
SampleDataManager.forceResetToSampleData(context: context)

// 恢復正常模式（Demo 後改回）
if SampleDataManager.shouldLoadSampleData(context: context) {
    SampleDataManager.loadSampleData(context: context)
}
```

---

## 💰 測試資料詳情

### 總計
- **平台數量**：10 個
- **訂閱項目**：10 個
- **每月總支出**：NT$ 3,504

---

### 1. Netflix
- **圖示**：📺 tv.fill
- **顏色**：紅色 (#E50914)
- **訂閱項目**：
  - 標準方案：NT$ 390 / 每月 5 號扣款 / 使用頻率：高（超值）

### 2. YouTube Premium
- **圖示**：▶️ play.rectangle.fill
- **顏色**：紅色 (#FF0000)
- **訂閱項目**：
  - 個人方案：NT$ 179 / 每月 15 號扣款 / 使用頻率：高（超值）

### 3. Spotify
- **圖示**：🎵 waveform
- **顏色**：綠色 (#1DB954)
- **訂閱項目**：
  - Premium 方案：NT$ 149 / 每月 20 號扣款 / 使用頻率：中等

### 4. Disney+
- **圖示**：✨ sparkles.tv.fill
- **顏色**：藍色 (#1D3F76)
- **訂閱項目**：
  - 標準方案：NT$ 270 / 每月 1 號扣款 / 使用頻率：中等

### 5. 巴哈姆特動畫瘋
- **圖示**：🎮 gamecontroller.fill
- **顏色**：青色 (#00B4B4)
- **訂閱項目**：
  - 豪華月票：NT$ 150 / 每月 10 號扣款 / 使用頻率：低（浪費）

### 6. Apple Music
- **圖示**：🎵 music.note
- **顏色**：紅色 (#FA243C)
- **訂閱項目**：
  - 個人方案：NT$ 150 / 每月 8 號扣款 / 使用頻率：高（超值）

### 7. iCloud+
- **圖示**：☁️ icloud.fill
- **顏色**：藍色 (#007AFF)
- **訂閱項目**：
  - 200GB 方案：NT$ 90 / 每月 12 號扣款 / 使用頻率：高（超值）

### 8. World Gym
- **圖示**：🏃 figure.run
- **顏色**：橘色 (#FF6B35)
- **訂閱項目**：
  - 月費會員：NT$ 1,200 / 每月 3 號扣款 / 使用頻率：低（浪費）

### 9. Adobe Creative Cloud
- **圖示**：🎨 paintbrush.fill
- **顏色**：紅色 (#FF0000)
- **訂閱項目**：
  - 攝影方案：NT$ 326 / 每月 25 號扣款 / 使用頻率：中等

### 10. ChatGPT Plus
- **圖示**：💬 bubble.left.and.bubble.right.fill
- **顏色**：綠色 (#10A37F)
- **訂閱項目**：
  - Plus 訂閱：NT$ 600 / 每月 18 號扣款 / 使用頻率：高（超值）

---

## 📈 使用頻率分布

- **高（超值）**：5 個項目 (Netflix, YouTube Premium, Apple Music, iCloud+, ChatGPT Plus)
- **中等**：3 個項目 (Spotify, Disney+, Adobe Creative Cloud)
- **低（浪費）**：2 個項目 (巴哈姆特動畫瘋, World Gym)

## 🎯 Demo 重點

這些測試資料可以展示：

1. ✅ **多樣化的訂閱服務**：涵蓋影音、音樂、雲端、健身、設計工具、AI 等
2. ✅ **使用頻率分析**：高、中、低三種層級，方便展示分析功能
3. ✅ **不同的扣款日期**：分散在每月不同日期
4. ✅ **合理的價格分布**：從 NT$ 90 到 NT$ 1,200
5. ✅ **顏色和圖示**：每個平台都有獨特的視覺識別

## 📦 打包匯出說明

### ✅ 正式發布版本

當您打包匯出給真實使用者時：

1. **使用者第一次安裝**：
   - ✅ 會自動載入這些測試資料
   - ✅ 讓使用者了解 App 的功能和介面
   - ✅ 提供良好的第一印象

2. **使用者開始使用**：
   - ✅ 可以直接編輯、刪除測試資料
   - ✅ 新增自己的真實訂閱
   - ✅ 資料會持久保存，不會被重置

3. **好處**：
   - 新使用者不會看到空白畫面
   - 有範例資料可以參考
   - 降低學習門檻

### 🚫 如果不想在正式版包含測試資料

如果您不希望正式版自動載入測試資料，可以這樣修改：

```swift
// 在 Subscription_ManagerApp.swift 中
#if DEBUG
// 只在開發模式下載入測試資料
if SampleDataManager.shouldLoadSampleData(context: context) {
    SampleDataManager.loadSampleData(context: context)
}
#endif
```

這樣測試資料只會在開發時出現，正式版會是空的。

---

**更新日期**：2025年12月9日  
**狀態**：✅ 測試資料已準備就緒（智能載入模式）
