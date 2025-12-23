import SwiftUI
import WidgetKit
import SwiftData

struct AddPlatformView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var icon: String = "creditcard.fill"
    @State private var selectedColor: Color = Color(hex: "808080")
    
    // This will be the source of truth that gets saved
    @State private var colorHex: String = "808080"

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Platform Preview")) {
                    HStack(spacing: 16) {
                        Image(systemName: icon)
                            .font(.largeTitle)
                            .frame(width: 60, height: 60)
                            .background(selectedColor)
                            .cornerRadius(10)
                            .foregroundColor(.white)
                        
                        TextField("Platform Name (e.g., Netflix)", text: $name)
                            .onChange(of: name) {
                                let style = PlatformStyleHelper.style(for: name)
                                self.icon = style.icon
                                self.colorHex = style.colorHex
                                self.selectedColor = Color(hex: style.colorHex)
                            }
                    }
                }
                
                Section(header: Text("Customize")) {
                    TextField("SF Symbol Name", text: $icon)
                    
                    ColorPicker("Platform Color", selection: $selectedColor, supportsOpacity: false)
                        .onChange(of: selectedColor) {
                            // When color picker changes, update the hex string for saving
                            self.colorHex = selectedColor.toHex() ?? "808080"
                        }
                }
            }
            .navigationTitle("新增平台")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        savePlatform()
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func savePlatform() {
        // Use the final hex string from the state
        let newPlatform = Platform(name: name, icon: icon, colorHex: colorHex)
        modelContext.insert(newPlatform)
        
        // 重新整理 Widget
        WidgetCenter.shared.reloadAllTimelines()
        print("🔄 已通知 Widget 重新整理")
    }
}

#Preview {
    AddPlatformView()
        .modelContainer(for: Platform.self, inMemory: true)
}
