import SwiftUI

// MARK: - Design System

enum DS {
    // Backgrounds
    static let panelBg = Color(hex: "0A0A0A")
    static let cardBg = Color(hex: "141414")
    static let cellBg = Color(hex: "0F0F0F")

    // Primary accent — warm orange
    static let accent = Color(hex: "FF6A00")
    static let accentLight = Color(hex: "FF9500")
    static let accentGradient = LinearGradient(
        colors: [accent, accentLight],
        startPoint: .leading,
        endPoint: .trailing
    )

    // Secondary palette
    static let blue = Color(hex: "3B82F6")
    static let teal = Color(hex: "2DD4BF")
    static let green = Color(hex: "34D399")
    static let yellow = Color(hex: "FBBF24")
    static let red = Color(hex: "EF4444")

    // Text
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.5)
    static let textTertiary = Color.white.opacity(0.28)

    // Layout
    static let cardPadding: CGFloat = 16
    static let cardSpacing: CGFloat = 10
    static let cornerRadius: CGFloat = 14

    // MARK: - Typography

    static func valueFont(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func labelFont(_ size: CGFloat = 11) -> Font {
        .system(size: size, weight: .medium)
    }

    static func titleFont(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .semibold)
    }

    static func sectionHeader() -> some View {
        EmptyView() // helper used inline
    }

    // MARK: - Formatters

    static func compactNumber(_ value: Int) -> String {
        let d = Double(value)
        if d >= 1_000_000_000 {
            return String(format: "%.2fB", d / 1_000_000_000)
        } else if d >= 1_000_000 {
            return String(format: "%.1fM", d / 1_000_000)
        } else if d >= 1_000 {
            return String(format: "%.1fK", d / 1_000)
        }
        return "\(value)"
    }

    static func formatDuration(ms: Int) -> String {
        let totalSeconds = ms / 1000
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    // MARK: - Model Helpers

    static func friendlyModelName(_ modelId: String) -> String {
        if modelId.contains("opus") {
            if modelId.contains("4-6") { return "Opus 4.6" }
            if modelId.contains("4-5") { return "Opus 4.5" }
            return "Opus"
        }
        if modelId.contains("sonnet") {
            if modelId.contains("4-5") { return "Sonnet 4.5" }
            return "Sonnet"
        }
        if modelId.contains("haiku") {
            if modelId.contains("4-5") { return "Haiku 4.5" }
            return "Haiku"
        }
        return String(modelId.prefix(20))
    }

    static func modelColor(_ modelId: String) -> Color {
        if modelId.contains("opus") { return accent }
        if modelId.contains("sonnet") { return blue }
        if modelId.contains("haiku") { return teal }
        return yellow
    }

    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}

// MARK: - Color Hex Init

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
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

// MARK: - Card Container

struct CardContainer<Content: View>: View {
    let title: String?
    let glow: Bool
    @ViewBuilder let content: Content

    init(title: String? = nil, glow: Bool = false, @ViewBuilder content: () -> Content) {
        self.title = title
        self.glow = glow
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title {
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(DS.textTertiary)
                    .tracking(1.5)
            }
            content
        }
        .padding(DS.cardPadding)
        .background {
            RoundedRectangle(cornerRadius: DS.cornerRadius)
                .fill(DS.cardBg)
                .shadow(color: glow ? DS.accent.opacity(0.06) : .clear, radius: 24, y: 0)
                .shadow(color: .black.opacity(0.5), radius: 12, y: 6)
        }
        .overlay(
            RoundedRectangle(cornerRadius: DS.cornerRadius)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(glow ? 0.15 : 0.08),
                            Color.white.opacity(0.03),
                            .clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.5
                )
        )
    }
}
