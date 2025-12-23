import SwiftUI
import SwiftData

struct UsageEvaluationView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let item: SubscriptionItem
    
    // 使用頻率選項（一週幾次）
    enum UsageFrequency: String, CaseIterable, Identifiable {
        case rarely = "3 次以下"
        case sometimes = "4-7 次"
        case often = "8-14 次"
        case veryOften = "15 次以上"
        
        var id: String { rawValue }
        
        var score: Double {
            switch self {
            case .rarely: return 0.2
            case .sometimes: return 0.5
            case .often: return 0.8
            case .veryOften: return 1.0
            }
        }
        
        var averageCount: Int {
            switch self {
            case .rarely: return 2
            case .sometimes: return 5
            case .often: return 11
            case .veryOften: return 20
            }
        }
    }
    
    // 使用時長選項（每次幾小時）
    enum UsageDuration: String, CaseIterable, Identifiable {
        case short = "30 分鐘以下"
        case medium = "30 分鐘 - 1 小時"
        case long = "1-2 小時"
        case veryLong = "2 小時以上"
        
        var id: String { rawValue }
        
        var score: Double {
            switch self {
            case .short: return 0.2
            case .medium: return 0.5
            case .long: return 0.8
            case .veryLong: return 1.0
            }
        }
        
        var averageMinutes: Int {
            switch self {
            case .short: return 15
            case .medium: return 45
            case .long: return 90
            case .veryLong: return 150
            }
        }
    }
    
    @State private var selectedFrequency: UsageFrequency = .sometimes
    @State private var selectedDuration: UsageDuration = .medium
    @State private var evaluationDate: Date = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("使用情況評估")) {
                    Text("請回答以下問題，幫助我們評估訂閱價值")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Section(header: Text("使用頻率")) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("過去一週使用了幾次？")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        VStack(spacing: 12) {
                            ForEach(UsageFrequency.allCases) { frequency in
                                Button {
                                    selectedFrequency = frequency
                                } label: {
                                    HStack {
                                        Image(systemName: selectedFrequency == frequency ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(selectedFrequency == frequency ? .blue : .gray)
                                            .font(.title3)
                                        
                                        Text(frequency.rawValue)
                                            .foregroundColor(.primary)
                                            .fontWeight(selectedFrequency == frequency ? .semibold : .regular)
                                        
                                        Spacer()
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(selectedFrequency == frequency ? Color.blue.opacity(0.1) : Color.clear)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(selectedFrequency == frequency ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1.5)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("使用時長")) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("平均每次使用多久？")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        VStack(spacing: 12) {
                            ForEach(UsageDuration.allCases) { duration in
                                Button {
                                    selectedDuration = duration
                                } label: {
                                    HStack {
                                        Image(systemName: selectedDuration == duration ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(selectedDuration == duration ? .blue : .gray)
                                            .font(.title3)
                                        
                                        Text(duration.rawValue)
                                            .foregroundColor(.primary)
                                            .fontWeight(selectedDuration == duration ? .semibold : .regular)
                                        
                                        Spacer()
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(selectedDuration == duration ? Color.blue.opacity(0.1) : Color.clear)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(selectedDuration == duration ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1.5)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section {
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.blue)
                        DatePicker("評估日期", selection: $evaluationDate, displayedComponents: .date)
                    }
                }
                
                // 即時評估結果
                Section(header: Text("評估結果")) {
                    let level = calculateUsageLevel()
                    let (description, color, icon) = getUsageInfo(level: level)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("使用頻率評估")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Image(systemName: icon)
                                Text(description)
                                    .fontWeight(.semibold)
                            }
                            .font(.title3)
                            .foregroundColor(color)
                            
                            if level < 0.3 {
                                Text("建議：考慮取消或降級訂閱")
                                    .font(.caption)
                                    .foregroundColor(.red)
                            } else if level >= 0.7 {
                                Text("建議：物超所值，建議繼續訂閱")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            } else {
                                Text("建議：持續觀察使用情況")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                        }
                        
                        Spacer()
                        
                        // 視覺化評分
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                            
                            Circle()
                                .trim(from: 0, to: level)
                                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            
                            Text("\(Int(level * 100))%")
                                .font(.headline)
                                .foregroundColor(color)
                        }
                        .frame(width: 60, height: 60)
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("記錄使用情況")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        saveUsageRecord()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func calculateUsageLevel() -> Double {
        let frequencyScore = selectedFrequency.score
        let durationScore = selectedDuration.score
        
        // 頻率權重 60%，時長權重 40%
        return frequencyScore * 0.6 + durationScore * 0.4
    }
    
    private func getUsageInfo(level: Double) -> (String, Color, String) {
        if level < 0.3 {
            return ("低（浪費）", .red, "hand.thumbsdown.fill")
        } else if level < 0.7 {
            return ("中等", .yellow, "hand.thumbsup.fill")
        } else {
            return ("高（超值）", .green, "crown.fill")
        }
    }
    
    private func saveUsageRecord() {
        let record = UsageRecord(
            date: evaluationDate,
            usageCount: selectedFrequency.averageCount,
            usageDuration: selectedDuration.averageMinutes
        )
        record.subscriptionItem = item
        
        modelContext.insert(record)
        
        // 更新上次評估日期
        item.lastEvaluationDate = evaluationDate
        
        try? modelContext.save()
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Platform.self, configurations: config)
    
    let platform = Platform(name: "Netflix", icon: "tv.fill", colorHex: "E50914")
    let item = SubscriptionItem(name: "標準方案", price: 390, billingDay: 5)
    item.platform = platform
    
    container.mainContext.insert(platform)
    
    return UsageEvaluationView(item: item)
        .modelContainer(container)
}
