# Widget 設定指南

## 問題：Widget 無法顯示內容

### 原因
在模擬器環境中，App Groups 功能可能無法正常運作，導致 Widget Extension 無法訪問主應用的資料庫。

### 解決方案

#### 方案 1：在實際設備上測試（推薦）
App Groups 在實際 iOS/iPadOS 設備上運作最佳。請在實際設備上測試 Widget 功能。

#### 方案 2：配置 App Groups（必要步驟）

1. **選擇主應用 Target**
   - 在 Xcode 中選擇專案
   - 選擇 "Subscription Manager" target
   - 點擊 "Signing & Capabilities" 標籤

2. **添加 App Groups Capability**
   - 點擊 "+ Capability" 按鈕
   - 搜尋並添加 "App Groups"
   - 勾選或創建 `group.com.Yueh.SubscriptionManager`

3. **為 Widget Extension 添加相同的 App Group**
   - 選擇 "SubscriptionWidget" target
   - 重複上述步驟
   - 確保使用**完全相同**的 App Group ID

4. **驗證 Entitlements 檔案**
   - 確認 `Subscription ManagerRelease.entitlements` 包含正確的 App Group
   - 確認 `SubscriptionWidgetExtension.entitlements` 包含相同的 App Group

#### 方案 3：臨時測試用的假數據（僅用於開發）

如果您需要在模擬器上查看 Widget 外觀，可以修改 `WidgetDataFetcher.swift` 添加測試數據：

```swift
func fetchData() -> (Double, SubscriptionItem?, [SubscriptionItem]) {
    // 在模擬器上使用假數據進行測試
    #if targetEnvironment(simulator)
    let testItem1 = SubscriptionItem(name: "Netflix", price: 390, billingDay: 5)
    let testItem2 = SubscriptionItem(name: "Spotify", price: 149, billingDay: 20)
    return (6713, testItem1, [testItem1, testItem2])
    #else
    // 實際設備上使用真實數據
    let platformsDescriptor = FetchDescriptor<Platform>()
    let allPlatforms = (try? modelContext.fetch(platformsDescriptor)) ?? []
    
    let totalMonthlyExpense = allPlatforms.reduce(0) { $0 + $1.totalAmount }
    let upcomingBillingItems = allPlatforms.flatMap { $0.items ?? [] }
        .filter { $0.isUpcomingBilling }
        .sorted { $0.daysUntilBilling < $1.daysUntilBilling }
    
    let nextUpcomingItem = upcomingBillingItems.first
    let nextThreeItems = Array(upcomingBillingItems.prefix(3))
    
    return (totalMonthlyExpense, nextUpcomingItem, nextThreeItems)
    #endif
}
```

### 當前狀態

目前的 `SharedModelContainer.swift` 已經配置為：
- ✅ 在實際設備上使用 App Group 共享資料
- ✅ 在模擬器上降級到本地存儲（主應用可以運作）
- ⚠️ 在模擬器上 Widget 將無法讀取主應用的資料

### 驗證清單

- [ ] 主應用 Target 已添加 App Groups capability
- [ ] Widget Extension Target 已添加 App Groups capability
- [ ] 兩個 Target 使用相同的 App Group ID: `group.com.Yueh.SubscriptionManager`
- [ ] 在實際 iOS/iPadOS 設備上測試

### 除錯提示

執行應用時，檢查 Xcode Console 的輸出：
- `✅ 使用 App Group 共享容器` - 表示成功
- `⚠️ 無法找到 App Group 容器` - 表示需要配置 App Groups

### 已知限制

- 在 iOS 模擬器中，App Groups 功能可能不穩定
- Widget 和主應用在模擬器中使用不同的沙盒環境
- 建議在實際設備上進行最終測試

### 下一步

1. 確保 Xcode 專案中正確配置了 App Groups
2. 在實際設備上安裝並測試應用
3. 添加 Widget 到主畫面
4. 驗證 Widget 是否顯示正確的訂閱資料
