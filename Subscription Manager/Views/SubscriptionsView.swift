import SwiftUI
import WidgetKit
import SwiftData

struct SubscriptionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var platforms: [Platform]
    
    @State private var showingAddPlatform = false
    @State private var evaluatingItem: SubscriptionItem?
    @State private var showingSettings = false
    
    private var totalMonthlyExpense: Double {
        platforms.reduce(0) { $0 + $1.totalAmount }
    }
    
    // 即將扣款的訂閱（3天內）
    private var upcomingBillingItems: [SubscriptionItem] {
        platforms.flatMap { $0.items ?? [] }
            .filter { $0.isUpcomingBilling }
            .sorted { $0.daysUntilBilling < $1.daysUntilBilling }
    }

    var body: some View {
        NavigationStack {
            List {
                // 即將扣款提醒
                if !upcomingBillingItems.isEmpty {
                    Section(header: Text("即將扣款")) {
                        ForEach(upcomingBillingItems) { item in
                            UpcomingBillingRowView(item: item) {
                                evaluatingItem = item
                            }
                        }
                    }
                }
                
                Section(header: Text("儀表板")) {
                    HStack {
                        Text("每月總支出")
                        Spacer()
                        Text(totalMonthlyExpense, format: .currency(code: "TWD").precision(.fractionLength(0)))
                            .fontWeight(.bold)
                    }
                }

                Section(header: Text("平台")) {
                    ForEach(platforms) { platform in
                        NavigationLink(destination: PlatformDetailView(platform: platform)) {
                            PlatformRowView(platform: platform)
                        }
                    }
                    .onDelete(perform: deletePlatforms)
                }
            }
            .navigationTitle("訂閱管理")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                ToolbarItem {
                    Button(action: {
                        showingAddPlatform = true
                    }) {
                        Label("新增平台", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddPlatform) {
                AddPlatformView()
            }
            .sheet(item: $evaluatingItem) { item in
                UsageEvaluationView(item: item)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }

    private func deletePlatforms(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let platform = platforms[index]
                // 刪除平台前，先取消其下所有訂閱項目的通知
                if let items = platform.items {
                    for item in items {
                        NotificationManager.shared.cancelNotification(for: item)
                    }
                }
                modelContext.delete(platform)
            }
            
            // 重新整理 Widget
            WidgetCenter.shared.reloadAllTimelines()
            print("🔄 已通知 Widget 重新整理")
        }
    }
}

// 即將扣款項目行視圖
struct UpcomingBillingRowView: View {
    let item: SubscriptionItem
    let onEvaluate: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.platform?.name ?? "")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(item.name)
                        .font(.headline)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(item.price, format: .currency(code: "TWD").precision(.fractionLength(0)))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                        Text("\(item.daysUntilBilling) 天後")
                    }
                    .font(.caption)
                    .foregroundColor(item.daysUntilBilling == 0 ? .red : .orange)
                }
            }
            
            Button {
                onEvaluate()
            } label: {
                HStack {
                    Image(systemName: "checkmark.circle")
                    Text("評估使用情況")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SubscriptionsView()
        .modelContainer(for: Platform.self, inMemory: true)
}
