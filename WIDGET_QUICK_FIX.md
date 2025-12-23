import SwiftUI
import SwiftData
import WidgetKit

struct PlatformDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let platform: Platform
    
    @State private var showingAddItem = false
    @State private var editingItem: SubscriptionItem?

    var body: some View {
        List {
            Section(header: Text("訂閱項目")) {
                if let items = platform.items, !items.isEmpty {
                    ForEach(items) { item in
                        Button {
                            editingItem = item
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text(item.price, format: .currency(code: "TWD").precision(.fractionLength(0)))
                                        .foregroundColor(.primary)
                                    Text("每月 \(item.billingDay) 號扣款")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    // 顯示上次評估時間
                                    if let lastEval = item.lastEvaluationDate {
                                        Text("上次評估：\(lastEval, format: .dateTime.month().day())")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 8) {
                                    // 使用頻率標籤（基於使用記錄）
                                    HStack {
                                        Text(item.usageDescription)
                                        Image(systemName: item.usageIcon)
                                    }
                                    .font(.caption)
                                    .padding(6)
                                    .background(item.usageColor.opacity(0.2))
                                    .foregroundColor(item.usageColor)
                                    .cornerRadius(8)
                                    
                                    // 顯示記錄數量
                                    if let recordCount = item.usageRecords?.count, recordCount > 0 {
                                        Text("\(recordCount) 筆記錄")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                    .onDelete(perform: deleteItems)
                } else {
                    Text("尚無訂閱項目，請新增一個！")
                }
            }
        }
        .navigationTitle(platform.name)
        .toolbar {
            ToolbarItem {
                Button(action: { showingAddItem = true }) {
                    Label("新增項目", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddItem) {
            AddSubscriptionItemView(platform: platform)
        }
        .sheet(item: $editingItem) { item in
            EditSubscriptionItemView(item: item)
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            guard let items = platform.items else { return }
            for index in offsets {
                let itemToDelete = items[index]
                NotificationManager.shared.cancelNotification(for: itemToDelete)
                modelContext.delete(itemToDelete)
            }
            
            // 重新整理 Widget
            WidgetCenter.shared.reloadAllTimelines()
            print("🔄 已通知 Widget 重新整理")
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Platform.self, configurations: config)
    let id: UUID
    let name: String
    let price: Double
    let nextBillingDate: Date
    let daysUntilBilling: Int
    
    init(from item: SubscriptionItem) {
        self.id = UUID()
        self.name = item.name
        self.price = item.price
        self.nextBillingDate = item.nextBillingDate
        self.daysUntilBilling = item.daysUntilBilling
    }
    
    // 用於預覽的便利初始化器
    init(name: String, price: Double, billingDay: Int) {
        self.id = UUID()
        self.name = name
        self.price = price
        
        let calendar = Calendar.current
        let today = Date()
        let currentDay = calendar.component(.day, from: today)
        
        // 計算下次扣款日期
        var dateComponents = calendar.dateComponents([.year, .month], from: today)
        dateComponents.day = billingDay
        
        var nextBillingDate = calendar.date(from: dateComponents) ?? today
        
        // 如果這個月的扣款日已經過了，移到下個月
        if billingDay < currentDay {
            nextBillingDate = calendar.date(byAdding: .month, value: 1, to: nextBillingDate) ?? nextBillingDate
        }
        
        self.nextBillingDate = nextBillingDate
        self.daysUntilBilling = calendar.dateComponents([.day], from: today, to: nextBillingDate).day ?? 0
    }
}

// MARK: - TimelineEntry 定義
// 定義 Widget 顯示的資料結構
struct SubscriptionEntry: TimelineEntry {
    let date: Date
    let totalMonthlyExpense: Double
    let upcomingBillingItem: SubscriptionItemSnapshot? // 即將扣款的項目快照
    let nextThreeUpcomingItems: [SubscriptionItemSnapshot] // 用於大型 Widget 顯示多個項目
    
    // 預設的初始化器
    init(date: Date, totalMonthlyExpense: Double, upcomingBillingItem: SubscriptionItemSnapshot? = nil, nextThreeUpcomingItems: [SubscriptionItemSnapshot] = []) {
        self.date = date
        self.totalMonthlyExpense = totalMonthlyExpense
        self.upcomingBillingItem = upcomingBillingItem
        self.nextThreeUpcomingItems = nextThreeUpcomingItems
    }
    
    // 佔位符條目，用於預覽
    static var placeholder: SubscriptionEntry {
        SubscriptionEntry(date: Date(), totalMonthlyExpense: 0)
    }
}

// MARK: - TimelineProvider 實作
// Provider 負責提供 Widget 的時間線，告訴 Widget 何時更新以及顯示什麼資料
struct Provider: TimelineProvider {
    typealias Entry = SubscriptionEntry

    // 佔位符：在 Widget 第一次載入時或沒有實際資料時顯示
    func placeholder(in context: Context) -> SubscriptionEntry {
        SubscriptionEntry(date: Date(), totalMonthlyExpense: 0, upcomingBillingItem: nil)
    }

    // 快照：在 Widget 庫中顯示或快速預覽時使用
    func getSnapshot(in context: Context, completion: @escaping (SubscriptionEntry) -> Void) {
        Task {
            let entry = await fetchData()
            completion(entry)
        }
    }

    // 時間線：提供一系列的條目，定義 Widget 在不同時間點顯示的內容
    func getTimeline(in context: Context, completion: @escaping (Timeline<SubscriptionEntry>) -> Void) {
        Task {
            print("🔄 Widget 正在更新時間線...")
            let entry = await fetchData()
            
            print("✅ Widget 獲取到數據 - 總支出: \(entry.totalMonthlyExpense)")
            if let item = entry.upcomingBillingItem {
                print("📌 即將扣款項目: \(item.name)")
            } else {
                print("⚠️ 沒有即將扣款的項目")
            }
            
            // 決定下次更新的時間
            let refreshDate: Date
            if let nextItem = entry.upcomingBillingItem {
                // 如果有即將到期的項目，就在它過期後的一小時更新
                refreshDate = Calendar.current.date(byAdding: .hour, value: 1, to: nextItem.nextBillingDate) ?? Date().addingTimeInterval(3600)
            } else {
                // 如果沒有，就 6 小時後更新
                refreshDate = Date().addingTimeInterval(3600 * 6)
            }

            let timeline = Timeline(entries: [entry], policy: .after(refreshDate))
            completion(timeline)
        }
    }

    /// 使用 ModelActor 從背景安全地獲取數據
    private func fetchData() async -> SubscriptionEntry {
        print("🚀 Widget Provider 開始獲取數據...")
        let fetcher = WidgetDataFetcher(modelContainer: SharedModelContainer.shared)
        let (totalExpense, upcomingItem, nextThree) = await fetcher.fetchData()
        
        print("📦 Widget Provider 完成獲取 - 總支出: \(totalExpense), 項目數: \(nextThree.count)")
        
        return SubscriptionEntry(
            date: Date(),
            totalMonthlyExpense: totalExpense,
            upcomingBillingItem: upcomingItem,
            nextThreeUpcomingItems: nextThree
        )
    }
}

// MARK: - Widget 的視圖定義
// 定義 Widget 在不同尺寸下的顯示外觀
struct SubscriptionWidgetEntryView : View {
    @Environment(\.widgetFamily) var family // 獲取當前 Widget 的尺寸家族
    var entry: Provider.Entry
    
    var body: some View {
        ZStack {
            // 背景
            ContainerRelativeShape()
                .fill(Color.orange.gradient) // 可以根據需求調整背景顏色
            
            VStack(alignment: .leading) {
                switch family {
                case .systemSmall:
                    SmallWidgetView(entry: entry)
                case .systemMedium:
                    MediumWidgetView(entry: entry)
                case .systemLarge:
                    LargeWidgetView(entry: entry)
                default:
                    Text("Unsupported Widget Size")
                }
            }
            .padding()
        }
    }
}

// MARK: - 各尺寸 Widget 的具體視圖
struct SmallWidgetView: View {
    var entry: Provider.Entry
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("本月總支出")
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
            Text(entry.totalMonthlyExpense, format: .currency(code: "TWD").precision(.fractionLength(0)))
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            Spacer()
            if let upcomingItem = entry.upcomingBillingItem {
                Text("下個扣款：\(upcomingItem.name)")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}

struct MediumWidgetView: View {
    var entry: Provider.Entry
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("本月總支出")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.8))
                Text(entry.totalMonthlyExpense, format: .currency(code: "TWD").precision(.fractionLength(0)))
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Spacer()
                Text(Date(), style: .date)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
                .background(Color.white.opacity(0.5))
            
            VStack(alignment: .leading) {
                if let upcomingItem = entry.upcomingBillingItem {
                    Text("即將扣款")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                    Text(upcomingItem.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    Text("\(upcomingItem.daysUntilBilling) 天後 (\(upcomingItem.nextBillingDate, format: .dateTime.month().day()))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    Text(upcomingItem.price, format: .currency(code: "TWD").precision(.fractionLength(0)))
                        .font(.callout)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                } else {
                    Text("近期無即將扣款項目")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct LargeWidgetView: View {
    var entry: Provider.Entry
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("本月總支出")
                .font(.headline)
                .foregroundColor(.white.opacity(0.8))
            Text(entry.totalMonthlyExpense, format: .currency(code: "TWD").precision(.fractionLength(0)))
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Divider()
                .background(Color.white.opacity(0.5))
                .padding(.vertical, 4)
            
            Text("即將扣款")
                .font(.headline)
                .foregroundColor(.white.opacity(0.8))
            
            if entry.nextThreeUpcomingItems.isEmpty {
                Text("近期無即將扣款項目")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            } else {
                ForEach(entry.nextThreeUpcomingItems.prefix(3)) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.name)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                            Text("\(item.daysUntilBilling) 天後 (\(item.nextBillingDate, format: .dateTime.month().day()))")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        Spacer()
                        Text(item.price, format: .currency(code: "TWD").precision(.fractionLength(0)))
                            .font(.callout)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .padding(.vertical, 2)
                }
            }
            Spacer()
        }
    }
}

// MARK: - Widget 主要結構
// 定義 Widget 的配置，包括名稱、描述和支持的尺寸
struct SubscriptionWidget: Widget {
    let kind: String = "SubscriptionWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            // 為了讓 Widget 能夠存取 SwiftData，我們需要將 modelContainer 傳遞進來
            SubscriptionWidgetEntryView(entry: entry)
                .modelContainer(SharedModelContainer.shared)
        }
        .configurationDisplayName("訂閱管理")
        .description("快速查看本月總支出及即將扣款的訂閱。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge]) // 支持所有尺寸
    }
}

// MARK: - 預覽
#Preview(as: .systemSmall) {
    SubscriptionWidget()
} timeline: {
    // 預覽資料 (小型)
    SubscriptionEntry(
        date: .now, 
        totalMonthlyExpense: 6713, 
        upcomingBillingItem: SubscriptionItemSnapshot(name: "Netflix 標準方案", price: 390, billingDay: 5)
    )
}

#Preview(as: .systemMedium) {
    SubscriptionWidget()
} timeline: {
    // 預覽資料 (中型)
    SubscriptionEntry(
        date: .now, 
        totalMonthlyExpense: 6713, 
        upcomingBillingItem: SubscriptionItemSnapshot(name: "Netflix 標準方案", price: 390, billingDay: 5)
    )
}

#Preview(as: .systemLarge) {
    SubscriptionWidget()
} timeline: {
    // 預覽資料 (大型)
    let item1 = SubscriptionItemSnapshot(name: "Netflix 標準方案", price: 390, billingDay: 5)
    let item2 = SubscriptionItemSnapshot(name: "Spotify Premium", price: 149, billingDay: 20)
    let item3 = SubscriptionItemSnapshot(name: "World Gym 月費", price: 1200, billingDay: 3)
    
    SubscriptionEntry(
        date: .now, 
        totalMonthlyExpense: 6713, 
        upcomingBillingItem: item1, 
        nextThreeUpcomingItems: [item1, item2, item3]
    )
}
