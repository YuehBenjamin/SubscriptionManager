import SwiftUI
import SwiftData
import Charts

struct AnalysisView: View {
    @Query private var platforms: [Platform]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    if platforms.flatMap({ $0.items ?? [] }).isEmpty {
                        ContentUnavailableView(
                            "尚無資料",
                            systemImage: "chart.bar.xaxis.ascending",
                            description: Text("請新增一些訂閱項目以查看分析。")
                        )
                    } else {
                        usageStatusBarChart
                    }
                }
                .navigationTitle("分析")
            }
            .padding()
        }
    }

    @ViewBuilder
    private var usageStatusBarChart: some View {
        VStack(alignment: .leading) {
            Text("各平台支出")
                .font(.headline)
                .padding(.horizontal)
            
            GeometryReader { geometry in
                ScrollView(.vertical, showsIndicators: true) {
                    Chart {
                        ForEach(platforms) { platform in
                            BarMark(
                                x: .value("總支出", platform.totalAmount),
                                y: .value("平台", platform.name)
                            )
                            .foregroundStyle(platform.usageColor)
                            .annotation(position: .trailing) {
                                Text(platform.totalAmount, format: .currency(code: "TWD").precision(.fractionLength(0)))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .frame(width: geometry.size.width - 40, height: max(CGFloat(platforms.count) * 60, 300))
                    .chartXAxis {
                        AxisMarks(position: .bottom) { value in
                            AxisGridLine()
                            AxisValueLabel()
                                .font(.caption2)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading) { value in
                            AxisValueLabel()
                                .font(.caption)
                        }
                    }
                }
            }
            .frame(height: 500)
            .padding(.horizontal)
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Platform.self, configurations: config)
    
    // Create dummy data
    let platform1 = Platform(name: "Streaming", icon: "tv", colorHex: "000000")
    let item1 = SubscriptionItem(name: "Netflix", price: 390, billingDay: 1)
    let item2 = SubscriptionItem(name: "Hulu", price: 270, billingDay: 1)
    item1.platform = platform1
    item2.platform = platform1
    
    let platform2 = Platform(name: "Music", icon: "music.note", colorHex: "000000")
    let item3 = SubscriptionItem(name: "Spotify", price: 149, billingDay: 1)
    item3.platform = platform2

    container.mainContext.insert(platform1)
    container.mainContext.insert(platform2)
    
    return AnalysisView()
        .modelContainer(container)
}
