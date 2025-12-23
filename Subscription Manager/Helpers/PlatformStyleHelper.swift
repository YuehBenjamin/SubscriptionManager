
import Foundation
import SwiftUI

struct PlatformStyle {
    let icon: String
    let colorHex: String
}

struct PlatformStyleHelper {
    static func style(for name: String) -> PlatformStyle {
        let lowercasedName = name.lowercased()

        if lowercasedName.contains("youtube") || lowercasedName.contains("yt") {
            return PlatformStyle(icon: "play.rectangle.fill", colorHex: "FF0000") // Red
        } else if lowercasedName.contains("twitch") {
            return PlatformStyle(icon: "bubble.right.fill", colorHex: "9146FF") // Purple
        } else if lowercasedName.contains("netflix") {
            return PlatformStyle(icon: "tv.fill", colorHex: "E50914") // Red
        } else if lowercasedName.contains("disney") { // A bit more generic for "disney+"
            return PlatformStyle(icon: "sparkles.tv.fill", colorHex: "1D3F76") // Blue
        } else if lowercasedName.contains("bahamut") || lowercasedName.contains("anime") || lowercasedName.contains("巴哈姆特") {
            return PlatformStyle(icon: "gamecontroller.fill", colorHex: "00B4B4") // Cyan/Teal
        } else if lowercasedName.contains("spotify") {
            return PlatformStyle(icon: "waveform", colorHex: "1DB954") // Green
        } else {
            return PlatformStyle(icon: "creditcard.fill", colorHex: "808080") // Gray
        }
    }
}
