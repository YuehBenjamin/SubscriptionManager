import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            SubscriptionsView()
                .tabItem {
                    Label("訂閱管理", systemImage: "list.dash")
                }
            
            AnalysisView()
                .tabItem {
                    Label("分析", systemImage: "chart.pie")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Platform.self, inMemory: true)
}
