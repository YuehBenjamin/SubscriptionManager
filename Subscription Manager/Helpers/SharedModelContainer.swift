import Foundation
import SwiftData

public class SharedModelContainer {
    public static let shared: ModelContainer = {
        let schema = Schema([
            Platform.self,
            SubscriptionItem.self,
            UsageRecord.self,
        ])
        
        let appGroupID = "group.com.Yueh.SubscriptionManager"
        
        // 取得共享容器的 URL
        let storeURL: URL
        let isUsingAppGroup: Bool
        
        if let groupContainerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) {
            // 生產環境：使用 App Group 共享容器
            storeURL = groupContainerURL.appendingPathComponent("SubscriptionManager.sqlite")
            isUsingAppGroup = true
            print("✅ 使用 App Group 共享容器: \(storeURL.path)")
        } else {
            // 開發/模擬器環境：使用系統臨時目錄的固定路徑
            // 這樣主應用和 Widget 可以訪問同一個位置
            let tempDir = FileManager.default.temporaryDirectory
            let sharedDir = tempDir.appendingPathComponent("SubscriptionManagerShared")
            
            // 確保目錄存在
            try? FileManager.default.createDirectory(at: sharedDir, withIntermediateDirectories: true)
            
            storeURL = sharedDir.appendingPathComponent("SubscriptionManager.sqlite")
            isUsingAppGroup = false
            print("⚠️ 模擬器模式：使用臨時共享目錄")
            print("📂 共享路徑: \(storeURL.path)")
            print("ℹ️ 主應用和 Widget 將共享此位置的數據")
        }
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            url: storeURL,
            cloudKitDatabase: .none
        )
        
        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            print("✅ 成功載入 ModelContainer")
            print("🔗 資料庫位置: \(storeURL.path)")
            return container
        } catch {
            fatalError("🚨 無法建立 ModelContainer: \(error)")
        }
    }()
}
