import SwiftUI
import SwiftData

struct PlatformRowView: View {
    let platform: Platform

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: platform.icon)
                .font(.title)
                .frame(width: 44, height: 44)
                .background(Color(hex: platform.colorHex))
                .cornerRadius(8)
                .foregroundColor(.white)

            VStack(alignment: .leading, spacing: 4) {
                Text(platform.name)
                    .font(.headline)
                Text("項目數：\(platform.items?.count ?? 0)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer(minLength: 12)

            Text(platform.totalAmount, format: .currency(code: "TWD").precision(.fractionLength(0)))
                .font(.body)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}

#Preview {
    let container = try! ModelContainer(for: Platform.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let examplePlatform = Platform(name: "Netflix", icon: "tv.fill", colorHex: "E50914")
    return PlatformRowView(platform: examplePlatform)
        .modelContainer(container)
}
