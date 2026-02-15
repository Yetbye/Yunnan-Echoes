import SwiftUI

extension Color {
    static let themeBackground = Color(hex: "F5F0E6")
    static let themePrimary = Color(hex: "8B4513")
    static let themeSecondary = Color(hex: "D2691E")
    static let themeAccent = Color(hex: "CD853F")
    static let themeText = Color(hex: "3E2723")
    static let themeTextLight = Color(hex: "6D4C41")
    static let themeCard = Color(hex: "FFFAF0")
    static let themeBorder = Color(hex: "D7CCC8")
    
    static let patternPink = Color(hex: "E91E63")
    static let patternRed = Color(hex: "C62828")
    static let patternGold = Color(hex: "FFB300")
    static let patternBlue = Color(hex: "1976D2")
    static let patternGreen = Color(hex: "388E3C")
    
    static let woodBrown = Color(hex: "8B7355")
    static let woodLight = Color(hex: "D4B896")
    static let inkBlack = Color(hex: "1A1A1A")
    static let paperWhite = Color(hex: "FDF5E6")
    
    static let scrollYellow = Color(hex: "F4E4BC")
    static let scrollBrown = Color(hex: "8B4513")
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

extension Font {
    static let titleLarge = Font.system(size: 32, weight: .bold, design: .serif)
    static let titleMedium = Font.system(size: 24, weight: .semibold, design: .serif)
    static let titleSmall = Font.system(size: 18, weight: .medium, design: .serif)
    static let bodyLarge = Font.system(size: 16, weight: .regular, design: .default)
    static let bodyMedium = Font.system(size: 14, weight: .regular, design: .default)
    static let bodySmall = Font.system(size: 12, weight: .regular, design: .default)
    static let caption = Font.system(size: 10, weight: .light, design: .default)
}
