import Foundation
import SwiftUI

// 用於在 UserDefaults 中儲存的鍵
let colorSchemeKey = "colorScheme"

// 定義顏色主題選項
enum ColorSchemeOption: String, CaseIterable, Identifiable, Hashable {
    case system = "自動"
    case light = "淺色"
    case dark = "深色"
    
    var id: String { self.rawValue }
    
    // 將我們的選項對應到 SwiftUI 的 ColorScheme
    var colorScheme: ColorScheme? {
        switch self {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return nil // nil 表示跟隨系統
        }
    }
}

@Observable
class ColorSchemeManager {
    // 當 currentScheme 的值改變時，didSet 會被觸發
    var currentScheme: ColorSchemeOption {
        didSet {
            // 將新的值儲存到 UserDefaults
            UserDefaults.standard.set(currentScheme.rawValue, forKey: colorSchemeKey)
        }
    }
    
    init() {
        // 從 UserDefaults 讀取已儲存的值
        let storedScheme = UserDefaults.standard.string(forKey: colorSchemeKey) ?? ""
        // 將讀取到的 String 轉換回 ColorSchemeOption enum
        self.currentScheme = ColorSchemeOption(rawValue: storedScheme) ?? .system
    }
}
