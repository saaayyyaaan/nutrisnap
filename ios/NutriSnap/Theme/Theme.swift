import SwiftUI

enum Theme {
    // Base surfaces — deep premium black with a warm graphite whisper
    static let cream = Color(red: 0.035, green: 0.035, blue: 0.045)
    static let creamDeep = Color(red: 0.015, green: 0.015, blue: 0.022)

    // Card surface — elevated dark (slightly darker than before to complement the deeper bg)
    static let card = Color(red: 0.075, green: 0.075, blue: 0.092)
    static let cardElevated = Color(red: 0.105, green: 0.105, blue: 0.125)
    static let hairline = Color.white.opacity(0.08)

    // ——— Black ↔ whitish gradient theme ———
    // Screen background — darker overall but keeps a clear gradient sweep from graphite → near-black → faint warm charcoal
    static let bgGradient = LinearGradient(
        stops: [
            .init(color: Color(red: 0.08, green: 0.08, blue: 0.095), location: 0.00),
            .init(color: Color(red: 0.035, green: 0.035, blue: 0.048), location: 0.45),
            .init(color: Color(red: 0.010, green: 0.010, blue: 0.018), location: 0.80),
            .init(color: Color(red: 0.055, green: 0.050, blue: 0.062), location: 1.00)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Card surface gradient — subtle graphite → slate, darker to sit on the deeper bg
    static let cardGradient = LinearGradient(
        colors: [
            Color(red: 0.115, green: 0.115, blue: 0.138),
            Color(red: 0.062, green: 0.062, blue: 0.078)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Option / pill surface gradient — a touch brighter at top
    static let optionGradient = LinearGradient(
        colors: [
            Color(red: 0.135, green: 0.135, blue: 0.160),
            Color(red: 0.072, green: 0.072, blue: 0.090)
        ],
        startPoint: .top, endPoint: .bottom
    )

    // Whitish gradient — for selected pills, primary CTAs, progress fills
    static let whiteGradient = LinearGradient(
        colors: [
            Color(red: 1.00, green: 1.00, blue: 1.00),
            Color(red: 0.80, green: 0.80, blue: 0.85)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Silver gradient — for accents, rings, strokes
    static let silverGradient = LinearGradient(
        colors: [
            Color(red: 0.95, green: 0.95, blue: 0.98),
            Color(red: 0.55, green: 0.56, blue: 0.62)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Text
    static let ink = Color(red: 0.97, green: 0.97, blue: 0.98)
    static let inkSoft = Color(red: 0.64, green: 0.65, blue: 0.70)
    static let inkMuted = Color(red: 0.42, green: 0.43, blue: 0.48)

    // Pure white accent (used for primary CTA pills, selected states)
    static let accent = Color(red: 0.97, green: 0.97, blue: 0.98)
    static let accentSoft = Color(red: 0.78, green: 0.78, blue: 0.82)

    // Premium gold/amber — used for CTAs, streak, premium accents
    static let premiumGold = Color(red: 1.00, green: 0.80, blue: 0.35)
    static let premiumAmber = Color(red: 0.97, green: 0.55, blue: 0.15)

    // Macro palette — vivid on dark, with rich saturated backgrounds
    static let calorieOrange = Color(red: 1.00, green: 0.62, blue: 0.25)
    static let calorieBg = Color(red: 0.52, green: 0.24, blue: 0.06)
    static let calorieDeep = Color(red: 0.28, green: 0.11, blue: 0.02)

    static let proteinPurple = Color(red: 1.00, green: 0.45, blue: 0.58)
    static let proteinBg = Color(red: 0.52, green: 0.12, blue: 0.22)
    static let proteinDeep = Color(red: 0.26, green: 0.05, blue: 0.11)

    static let fatGreen = Color(red: 0.45, green: 0.74, blue: 1.00)
    static let fatBg = Color(red: 0.10, green: 0.24, blue: 0.52)
    static let fatDeep = Color(red: 0.04, green: 0.10, blue: 0.28)

    static let carbBlue = Color(red: 0.40, green: 0.90, blue: 0.58)
    static let carbBg = Color(red: 0.08, green: 0.36, blue: 0.20)
    static let carbDeep = Color(red: 0.03, green: 0.18, blue: 0.10)
    static let carbGreen = Color(red: 0.40, green: 0.86, blue: 0.55)

    static let summaryBg = Color(red: 0.14, green: 0.09, blue: 0.22)
    static let mealBg = Color(red: 0.08, green: 0.12, blue: 0.22)
}

extension View {
    func softCard(padding: CGFloat = 20) -> some View {
        self
            .padding(padding)
            .background(Theme.cardGradient, in: .rect(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Theme.hairline, lineWidth: 1)
            )
    }

    /// Full-screen gradient background (black → charcoal whitish mix).
    func screenBg() -> some View {
        self.background(Theme.bgGradient.ignoresSafeArea())
    }
}

/// Ambient glow: two radial highlights over the dark gradient for depth.
struct AmbientBackdrop: View {
    var body: some View {
        ZStack {
            Theme.bgGradient.ignoresSafeArea()
            RadialGradient(
                colors: [Color.white.opacity(0.07), Color.clear],
                center: .topLeading,
                startRadius: 0, endRadius: 420
            )
            .blendMode(.screen)
            .ignoresSafeArea()
            RadialGradient(
                colors: [Color.white.opacity(0.04), Color.clear],
                center: .bottomTrailing,
                startRadius: 0, endRadius: 520
            )
            .blendMode(.screen)
            .ignoresSafeArea()
        }
    }
}
