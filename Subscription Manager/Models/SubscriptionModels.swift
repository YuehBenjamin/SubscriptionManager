import Foundation
import SwiftData
import SwiftUI

// 使用記錄
@Model
final class UsageRecord {
    var date: Date
    var usageCount: Int // 使用次數
    var usageDuration: Int // 使用時長（分鐘）
    var subscriptionItem: SubscriptionItem?
    
    init(date: Date, usageCount: Int, usageDuration: Int) {
        self.date = date
        self.usageCount = usageCount
        self.usageDuration = usageDuration
    }
}

@Model
final class Platform {
    @Attribute(.unique) var name: String
    var icon: String
    var colorHex: String
    @Relationship(deleteRule: .cascade, inverse: \SubscriptionItem.platform)
    var items: [SubscriptionItem]?

    init(name: String, icon: String, colorHex: String) {
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
    }

    var totalAmount: Double {
        items?.reduce(0, { $0 + $1.price }) ?? 0
    }
    
    // 計算平均使用頻率（基於使用記錄）
    var averageUsageLevel: Double {
        guard let items = items, !items.isEmpty else { return 0.5 }
        let totalUsage = items.reduce(0.0) { $0 + $1.usageLevel }
        return totalUsage / Double(items.count)
    }
    
    // 根據平均使用頻率返回顏色
    var usageColor: Color {
        let level = averageUsageLevel
        if level < 0.3 { return .red }
        else if level < 0.7 { return .yellow }
        else { return .green }
    }
}

@Model
final class SubscriptionItem {
    var name: String
    var price: Double
    var billingDay: Int
    var tier: String?
    var platform: Platform?
    @Relationship(deleteRule: .cascade, inverse: \UsageRecord.subscriptionItem)
    var usageRecords: [UsageRecord]?
    
    // 上次評估日期
    var lastEvaluationDate: Date?
    
    init(name: String, price: Double, billingDay: Int, tier: String? = nil) {
        self.name = name
        self.price = price
        self.billingDay = billingDay
        self.tier = tier
        self.lastEvaluationDate = nil
    }
    
    // 計算使用頻率（0-1，0最低，1最高）
    var usageLevel: Double {
        guard let records = usageRecords, !records.isEmpty else { return 0.5 }
        
        // 取最近30天的記錄
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        let recentRecords = records.filter { $0.date >= thirtyDaysAgo }
        
        guard !recentRecords.isEmpty else { return 0.5 }
        
        // 計算平均每週使用次數
        let totalCount = recentRecords.reduce(0) { $0 + $1.usageCount }
        let avgWeeklyUsage = Double(totalCount) / 4.0 // 假設一個月4週
        
        // 計算平均每次使用時長
        let totalDuration = recentRecords.reduce(0) { $0 + $1.usageDuration }
        let avgDuration = Double(totalDuration) / Double(recentRecords.count)
        
        // 綜合評分：使用次數權重0.6，使用時長權重0.4
        let countScore = min(avgWeeklyUsage / 7.0, 1.0) // 每週7次為滿分
        let durationScore = min(avgDuration / 120.0, 1.0) // 120分鐘為滿分
        
        return countScore * 0.6 + durationScore * 0.4
    }
    
    // 使用頻率描述
    var usageDescription: String {
        let level = usageLevel
        if level < 0.3 { return "低（浪費）" }
        else if level < 0.7 { return "中等" }
        else { return "高（超值）" }
    }
    
    // 使用頻率顏色
    var usageColor: Color {
        let level = usageLevel
        if level < 0.3 { return .red }
        else if level < 0.7 { return .yellow }
        else { return .green }
    }
    
    // 使用頻率圖示
    var usageIcon: String {
        let level = usageLevel
        if level < 0.3 { return "hand.thumbsdown.fill" }
        else if level < 0.7 { return "hand.thumbsup.fill" }
        else { return "crown.fill" }
    }
    
    // 計算下次扣款日期
    var nextBillingDate: Date {
        let calendar = Calendar.current
        let today = Date()
        let currentMonth = calendar.component(.month, from: today)
        let currentYear = calendar.component(.year, from: today)
        let currentDay = calendar.component(.day, from: today)
        
        var components = DateComponents()
        components.year = currentYear
        components.month = currentMonth
        components.day = billingDay
        
        guard let thisMonthBilling = calendar.date(from: components) else { return today }
        
        // 如果本月扣款日已過，返回下個月的扣款日
        if currentDay >= billingDay {
            return calendar.date(byAdding: .month, value: 1, to: thisMonthBilling) ?? today
        } else {
            return thisMonthBilling
        }
    }
    
    // 距離下次扣款的天數
    var daysUntilBilling: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: Date(), to: nextBillingDate).day ?? 0
        return max(0, days)
    }
    
    // 是否即將扣款（3天內）
    var isUpcomingBilling: Bool {
        return daysUntilBilling <= 3
    }
}
