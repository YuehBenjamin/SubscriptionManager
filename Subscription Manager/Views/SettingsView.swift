import SwiftUI

struct SettingsView: View {
    @Environment(ColorSchemeManager.self) private var colorSchemeManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        @Bindable var bindableManager = colorSchemeManager
        NavigationStack {
            Form {
                Section(header: Text("外觀")) {
                    Picker("顏色主題", selection: $bindableManager.currentScheme) {
                        ForEach(ColorSchemeOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("關於")) {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(ColorSchemeManager())
}
