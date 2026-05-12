import SwiftUI

enum AppTheme {
    static let skyMist = Color(hex: 0xF7FBFF)
    static let mintMist = Color(hex: 0xEFFAF7)
    static let lavenderMist = Color(hex: 0xF6F3FF)
    static let mint = Color(hex: 0x7DDDC3)
    static let sky = Color(hex: 0x8EC5FF)
    static let lavender = Color(hex: 0xC8B6FF)
    static let coral = Color(hex: 0xFFB7B2)
    static let ink = Color(hex: 0x26323F)
    static let secondaryInk = Color(hex: 0x6D7A86)
    static let card = Color.white.opacity(0.68)
    static let glassStroke = Color.white.opacity(0.82)
    static let shadow = Color(hex: 0x8EC5FF, opacity: 0.16)

    static let background = skyMist
    static let secondaryBackground = mintMist
    static let softGreen = mint
    static let quietBlue = sky
    static let duskPurple = lavender
    static let clay = coral
    static let walked = Color(hex: 0x90A4B8)
    static let future = Color.white.opacity(0.74)

    static let primaryGradient = LinearGradient(
        colors: [mint, sky],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let softGradient = LinearGradient(
        colors: [sky.opacity(0.28), mint.opacity(0.24), lavender.opacity(0.22)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: UInt, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

extension View {
    func lifeCardStyle() -> some View {
        padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(AppTheme.glassStroke, lineWidth: 1)
            )
            .shadow(color: AppTheme.shadow, radius: 24, x: 0, y: 14)
    }
}
