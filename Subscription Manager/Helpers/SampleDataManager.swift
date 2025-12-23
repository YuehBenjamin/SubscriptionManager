import Foundation
import SwiftData

/// 測試資料管理器
class SampleDataManager {
    
    static func shouldLoadSampleData(context: ModelContext) -> Bool {
        let descriptor = FetchDescriptor<Platform>()
        let existingPlatforms = (try? context.fetch(descriptor)) ?? []
        return existingPlatforms.isEmpty
    }
    
    static func clearAllData(context: ModelContext) {
        let platformDescriptor = FetchDescriptor<Platform>()
        if let platforms = try? context.fetch(platformDescriptor) {
            for platform in platforms {
                context.delete(platform)
            }
        }
        try? context.save()
    }
    
    static func forceResetToSampleData(context: ModelContext) {
        clearAllData(context: context)
        loadSampleData(context: context)
        print("🔄 已強制重置為測試資料")
    }
    
    static func loadSampleData(context: ModelContext) {
        // 檢查是否已有資料，避免重複載入
        let descriptor = FetchDescriptor<Platform>()
        let existingPlatforms = (try? context.fetch(descriptor)) ?? []
        
        if !existingPlatforms.isEmpty {
            print("ℹ️ 資料庫已有資料，跳過載入測試資料")
            return
        }
        
        print("🔄 開始載入測試資料...")
        
        // 1. Netflix 平台
        let netflix = Platform(name: "Netflix", icon: "tv.fill", colorHex: "E50914")
        let netflixStandard = SubscriptionItem(name: "標準方案", price: 390, billingDay: 5)
        let netflixPremium = SubscriptionItem(name: "高級方案", price: 490, billingDay: 5)
        netflixStandard.platform = netflix
        netflixPremium.platform = netflix
        context.insert(netflix)
        
        // 2. YouTube Premium
        let youtube = Platform(name: "YouTube Premium", icon: "play.rectangle.fill", colorHex: "FF0000")
        let youtubePremium = SubscriptionItem(name: "個人方案", price: 179, billingDay: 15)
        youtubePremium.platform = youtube
        context.insert(youtube)
        
        // 3. Spotify
        let spotify = Platform(name: "Spotify", icon: "waveform", colorHex: "1DB954")
        let spotifyPremium = SubscriptionItem(name: "Premium 方案", price: 149, billingDay: 20)
        spotifyPremium.platform = spotify
        context.insert(spotify)
        
        // 4. Disney+
        let disney = Platform(name: "Disney+", icon: "sparkles.tv.fill", colorHex: "1D3F76")
        let disneyStandard = SubscriptionItem(name: "標準方案", price: 270, billingDay: 1)
        disneyStandard.platform = disney
        context.insert(disney)
        
        // 5. 巴哈姆特動畫瘋
        let bahamut = Platform(name: "巴哈姆特動畫瘋", icon: "gamecontroller.fill", colorHex: "00B4B4")
        let bahamutPremium = SubscriptionItem(name: "豪華月票", price: 150, billingDay: 10)
        bahamutPremium.platform = bahamut
        context.insert(bahamut)
        
        // 6. Apple 服務平台
        let apple = Platform(name: "Apple", icon: "applelogo", colorHex: "000000")
        let appleMusic = SubscriptionItem(name: "Apple Music 個人方案", price: 150, billingDay: 8)
        let icloud = SubscriptionItem(name: "iCloud+ 200GB", price: 90, billingDay: 8)
        let appleTVPlus = SubscriptionItem(name: "Apple TV+", price: 170, billingDay: 8)
        appleMusic.platform = apple
        icloud.platform = apple
        appleTVPlus.platform = apple
        context.insert(apple)
        
        // 7. World Gym
        let gym = Platform(name: "World Gym", icon: "figure.run", colorHex: "FF6B35")
        let gymMembership = SubscriptionItem(name: "月費會員", price: 1200, billingDay: 3)
        gymMembership.platform = gym
        context.insert(gym)
        
        // 8. Adobe Creative Cloud
        let adobe = Platform(name: "Adobe Creative Cloud", icon: "paintbrush.fill", colorHex: "FF0000")
        let adobePhotography = SubscriptionItem(name: "攝影方案", price: 326, billingDay: 25)
        adobePhotography.platform = adobe
        context.insert(adobe)
        
        // 9. ChatGPT Plus
        let chatgpt = Platform(name: "ChatGPT Plus", icon: "bubble.left.and.bubble.right.fill", colorHex: "10A37F")
        let chatgptPlus = SubscriptionItem(name: "Plus 訂閱", price: 600, billingDay: 18)
        chatgptPlus.platform = chatgpt
        context.insert(chatgpt)
        
        // 10. Microsoft 365
        let microsoft = Platform(name: "Microsoft 365", icon: "square.grid.2x2.fill", colorHex: "0078D4")
        let office365 = SubscriptionItem(name: "家用版", price: 320, billingDay: 12)
        office365.platform = microsoft
        context.insert(microsoft)
        
        // 11. Twitch
        let twitch = Platform(name: "Twitch", icon: "bubble.right.fill", colorHex: "9146FF")
        let twitchStreamer1 = SubscriptionItem(name: "實況主 Shroud", price: 160, billingDay: 7)
        let twitchStreamer2 = SubscriptionItem(name: "實況主 Pokimane", price: 160, billingDay: 14)
        twitchStreamer1.platform = twitch
        twitchStreamer2.platform = twitch
        context.insert(twitch)
        
        // 12. LINE
        let line = Platform(name: "LINE", icon: "message.fill", colorHex: "00B900")
        let lineStickers = SubscriptionItem(name: "貼圖超值方案", price: 120, billingDay: 22)
        lineStickers.platform = line
        context.insert(line)
        
        // 13. Notion
        let notion = Platform(name: "Notion", icon: "doc.text.fill", colorHex: "000000")
        let notionPersonal = SubscriptionItem(name: "個人專業版", price: 240, billingDay: 16)
        notionPersonal.platform = notion
        context.insert(notion)
        
        // 14. Hahow 好學校
        let hahow = Platform(name: "Hahow 好學校", icon: "graduationcap.fill", colorHex: "FF6F5E")
        let hahowUnlimited = SubscriptionItem(name: "無限方案", price: 999, billingDay: 28)
        hahowUnlimited.platform = hahow
        context.insert(hahow)
        
        // 15. Canva Pro
        let canva = Platform(name: "Canva Pro", icon: "photo.fill", colorHex: "00C4CC")
        let canvaPro = SubscriptionItem(name: "Pro 方案", price: 390, billingDay: 11)
        canvaPro.platform = canva
        context.insert(canva)
        
        // --- 為部分項目加入使用記錄 ---
        
        // 1. Netflix (高使用率)
        generateUsageRecords(for: netflixStandard, in: context, count: 15, withinDays: 30, usageCountRange: 1...3, usageDurationRange: 60...180)
        
        // 2. Spotify (中等使用率)
        generateUsageRecords(for: spotifyPremium, in: context, count: 8, withinDays: 30, usageCountRange: 1...2, usageDurationRange: 30...120)

        // 3. World Gym (低使用率)
        generateUsageRecords(for: gymMembership, in: context, count: 2, withinDays: 60, startFrom: 31, usageCountRange: 1...1, usageDurationRange: 45...90)

        // 4. ChatGPT (高使用率)
        generateUsageRecords(for: chatgptPlus, in: context, count: 25, withinDays: 30, usageCountRange: 2...8, usageDurationRange: 10...60)
        
        try? context.save()
        
        print("✅ 測試資料載入完成！")
        print("📊 總共 15 個平台，20 個訂閱項目")
        print("💰 每月總支出：NT$ 6,713")
    }
    
    /// 產生指定數量的隨機使用記錄
    /// - Parameters:
    ///   - item: 要加入記錄的訂閱項目
    ///   - context: ModelContext
    ///   - count: 要產生的記錄數量
    ///   - days: 記錄分佈在過去的幾天內
    ///   - startFrom: 從幾天前開始，預設為0 (今天)
    ///   - usageCountRange: 每次使用次數的隨機範圍
    ///   - usageDurationRange: 每次使用時長的隨機範圍（分鐘）
    private static func generateUsageRecords(for item: SubscriptionItem, in context: ModelContext, count: Int, withinDays days: Int, startFrom: Int = 0, usageCountRange: ClosedRange<Int>, usageDurationRange: ClosedRange<Int>) {
        let calendar = Calendar.current
        for _ in 0..<count {
            let randomDay = Int.random(in: startFrom..<(startFrom + days))
            if let randomDate = calendar.date(byAdding: .day, value: -randomDay, to: Date()) {
                let usageCount = Int.random(in: usageCountRange)
                let usageDuration = Int.random(in: usageDurationRange)
                let record = UsageRecord(date: randomDate, usageCount: usageCount, usageDuration: usageDuration)
                record.subscriptionItem = item
                context.insert(record)
            }
        }
    }
}
