import SwiftUI
import WidgetKit
import SwiftData
import Charts

struct EditSubscriptionItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let item: SubscriptionItem
    
    @State private var name: String
    @State private var price: Double
    @State private var billingDay: Int
    @State private var showingDayPicker = false
    @State private var showingUsageEvaluation = false
    
    init(item: SubscriptionItem) {
        self.item = item
        _name = State(initialValue: item.name)
        _price = State(initialValue: item.price)
        _billingDay = State(initialValue: item.billingDay)
    }
    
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
                
                // 使用頻率折線圖
                if let records = item.usageRecords, !records.isEmpty {
                    Section(header: Text("歷史使用頻率")) {
                        UsageChartView(records: records)
                            .frame(height: 200)
                            .padding(.vertical, 8)
                        
                        HStack {
                            Text("目前評估")
                                .font(.caption)
                            Spacer()
                            HStack {
                                Text(item.usageDescription)
                                Image(systemName: item.usageIcon)
                            }
                            .font(.caption)
                            .padding(6)
                            .background(item.usageColor.opacity(0.2))
                            .foregroundColor(item.usageColor)
                            .cornerRadius(8)
                        }
                    }
                } else {
                    Section(header: Text("使用記錄")) {
                        Text("尚無使用記錄。點擊下方按鈕記錄您的使用情況。")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section {
                    Button {
                        showingUsageEvaluation = true
                    } label: {
                        HStack {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                            Text("記錄使用情況")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("編輯訂閱")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        saveChanges()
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
            .sheet(isPresented: $showingUsageEvaluation) {
                UsageEvaluationView(item: item)
            }
        }
    }
    
    private func saveChanges() {
        item.name = name
        item.price = price
        item.billingDay = billingDay
        
        try? modelContext.save()
        NotificationManager.shared.scheduleNotification(for: item)
        
        // 重新整理 Widget
        WidgetCenter.shared.reloadAllTimelines()
        print("🔄 已通知 Widget 重新整理")
    }
}

// 使用頻率折線圖
struct UsageChartView: View {
    let records: [UsageRecord]
    
    var sortedRecords: [UsageRecord] {
        records.sorted { $0.date < $1.date }.suffix(30)
    }
    
    var body: some View {
        Chart {
            ForEach(Array(sortedRecords.enumerated()), id: \.element.id) { index, record in
                LineMark(
                    x: .value("日期", record.date, unit: .day),
                    y: .value("使用次數", record.usageCount)
                )
                .foregroundStyle(.blue)
                .interpolationMethod(.catmullRom)
                
                PointMark(
                    x: .value("日期", record.date, unit: .day),
                    y: .value("使用次數", record.usageCount)
                )
                .foregroundStyle(.blue)
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) { value in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month().day())
            }
        }
        .chartYAxis {
            AxisMarks { value in
                AxisGridLine()
                AxisValueLabel()
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Platform.self, configurations: config)
    
    let platform = Platform(name: "Netflix", icon: "tv.fill", colorHex: "E50914")
    let item = SubscriptionItem(name: "標準方案", price: 390, billingDay: 5)
    item.platform = platform
    
    container.mainContext.insert(platform)
    
    return EditSubscriptionItemView(item: item)
        .modelContainer(container)
}
