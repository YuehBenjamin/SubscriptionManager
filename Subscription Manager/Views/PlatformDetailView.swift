import SwiftUI
import WidgetKit
import SwiftData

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
    
    let item1 = SubscriptionItem(name: "標準方案", price: 390, billingDay: 15)
    let item2 = SubscriptionItem(name: "高級方案", price: 490, billingDay: 1)
    let examplePlatform = Platform(name: "Netflix", icon: "tv.fill", colorHex: "E50914")
    item1.platform = examplePlatform
    item2.platform = examplePlatform
    
    container.mainContext.insert(examplePlatform)

    return NavigationStack {
        PlatformDetailView(platform: examplePlatform)
    }
    .modelContainer(container)
}
