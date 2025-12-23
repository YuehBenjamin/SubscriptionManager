import Foundation
import SwiftData

@ModelActor
actor WidgetDataFetcher {
    
    /// 從 SwiftData 數據庫中安全地獲取 Widget 所需的數據。
    /// - Returns: 一個元組，包含總月費、下一個即將扣款的項目快照，以及接下來的三個扣款項目快照。
    func fetchData() -> (Double, SubscriptionItemSnapshot?, [SubscriptionItemSnapshot]) {
        
        print("🔍 Widget 開始獲取數據...")
        
        // 獲取所有平台數據
        let platformsDescriptor = FetchDescriptor<Platform>()
        
        do {
            let allPlatforms = try modelContext.fetch(platformsDescriptor)
            print("📊 Widget 找到 \(allPlatforms.count) 個平台")
            
            // 如果沒有數據，返回空數據（不再自動載入）
            if allPlatforms.isEmpty {
                print("⚠️ Widget 數據庫為空")
                print("ℹ️ 請在主應用中添加訂閱項目")
                return (0, nil, [])
            }
            
            return calculateData(from: allPlatforms)
            
        } catch {
            print("❌ Widget 獲取數據失敗: \(error)")
            return (0, nil, [])
        }
    }
    
    /// 從平台列表計算數據
    private func calculateData(from platforms: [Platform]) -> (Double, SubscriptionItemSnapshot?, [SubscriptionItemSnapshot]) {
        // 列出所有平台的詳細信息
        for platform in platforms {
            print("   - 平台: \(platform.name), 項目數: \(platform.items?.count ?? 0), 總額: \(platform.totalAmount)")
        }
        
        // 計算總月費
        let totalMonthlyExpense = platforms.reduce(0) { $0 + $1.totalAmount }
        print("💰 總月費: \(totalMonthlyExpense)")
        
        // 獲取並排序即將扣款的項目
        let upcomingBillingItems = platforms.flatMap { $0.items ?? [] }
            .filter { $0.isUpcomingBilling }
            .sorted { $0.daysUntilBilling < $1.daysUntilBilling }
        
        print("📅 找到 \(upcomingBillingItems.count) 個即將扣款的項目 (3天內)")
        
        let nextUpcomingItem = upcomingBillingItems.first
        let nextThreeItems = Array(upcomingBillingItems.prefix(3))
        
        if let nextItem = nextUpcomingItem {
            print("⏰ 下個扣款: \(nextItem.name) - \(nextItem.daysUntilBilling) 天後, 金額: \(nextItem.price)")
        } else {
            print("ℹ️ 沒有即將扣款的項目")
        }
        
        // 轉換為快照，避免持有 SwiftData 模型引用
        let nextItemSnapshot = nextUpcomingItem.map { SubscriptionItemSnapshot(from: $0) }
        let nextThreeSnapshots = nextThreeItems.map { SubscriptionItemSnapshot(from: $0) }
        
        return (totalMonthlyExpense, nextItemSnapshot, nextThreeSnapshots)
    }
}


