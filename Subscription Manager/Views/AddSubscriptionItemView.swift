import SwiftUI
import WidgetKit
import SwiftData

struct AddSubscriptionItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let platform: Platform

    @State private var name: String = ""
    @State private var price: Double = 0.0
    @State private var billingDay: Int = 1
    @State private var showingDayPicker = false
    
    private var priceFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "TWD"
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        return formatter
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("訂閱詳情")) {
                    TextField("名稱（例如：標準方案）", text: $name)
                    
                    TextField("價格", value: $price, formatter: priceFormatter)
                        .keyboardType(.numberPad)
                    
                    Button {
                        showingDayPicker = true
                    } label: {
                        HStack {
                            Text("扣款日")
                                .foregroundColor(.primary)
                            Spacer()
                            Text("每月 \(billingDay) 號")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section {
                    Text("App 會在扣款前 3 天提醒您評估使用情況，幫助您決定是否繼續訂閱。")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("新增項目")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        saveItem()
                        dismiss()
                    }
                    .disabled(name.isEmpty || price <= 0)
                }
            }
            .sheet(isPresented: $showingDayPicker) {
                NavigationStack {
                    VStack {
                        Picker("選擇扣款日", selection: $billingDay) {
                            ForEach(1...31, id: \.self) { day in
                                Text("\(day) 號").tag(day)
                            }
                        }
                        .pickerStyle(.wheel)
                        .labelsHidden()
                    }
                    .navigationTitle("選擇扣款日")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("完成") {
                                showingDayPicker = false
                            }
                        }
                    }
                }
                .presentationDetents([.height(300)])
            }
        }
    }
    
    private func saveItem() {
        let newItem = SubscriptionItem(name: name, price: price, billingDay: billingDay)
        newItem.platform = platform
        modelContext.insert(newItem)
        NotificationManager.shared.scheduleNotification(for: newItem)
        
        // 重新整理 Widget
        WidgetCenter.shared.reloadAllTimelines()
        print("🔄 已通知 Widget 重新整理")
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Platform.self, configurations: config)
    let examplePlatform = Platform(name: "Netflix", icon: "tv.fill", colorHex: "E50914")

    return AddSubscriptionItemView(platform: examplePlatform)
        .modelContainer(container)
}
