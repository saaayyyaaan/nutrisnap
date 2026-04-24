import SwiftUI

enum Theme {
    // Base surfaces — soft warm cream (near-white)
    // NOTE: `cream` is used in two contexts across the app:
    //   1. As a foreground on dark CTA buttons (so it must be light)
    //   2. As a soft background in a few places (MealRow, AddMealView root)
    // We pick a near-white cream so it works in both roles.
    static let cream = Color(red: 0.985, green: 0.980, blue: 0.970)
    static let creamDeep = Color(red: 0.965, green: 0.955, blue: 0.938)

    // Card surface — soft elevated white with a whisper of warmth
    static let card = Color(red: 0.995, green: 0.990, blue: 0.982)
    static let cardElevated = Color(red: 0.975, green: 0.968, blue: 0.955)
    static let hairline = Color.black.opacity(0.06)

    // ——— Whitish gradient light theme ———
    // Screen background — soft cream → white → faint warm gray sweep
    static let bgGradient = LinearGradient(
        stops: [
            .init(color: Color(red: 0.995, green: 0.990, blue: 0.978), location: 0.00),
            .init(color: Color(red: 0.975, green: 0.968, blue: 0.952), location: 0.45),
            .init(color: Color(red: 0.962, green: 0.952, blue: 0.935), location: 0.80),
            .init(color: Color(red: 0.978, green: 0.970, blue: 0.955), location: 1.00)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Card surface gradient — soft white → off-white
    static let cardGradient = LinearGradient(
        colors: [
            Color(red: 1.00, green: 0.998, blue: 0.992),
            Color(red: 0.968, green: 0.960, blue: 0.946)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Option / pill surface gradient — slightly warmer
    static let optionGradient = LinearGradient(
        colors: [
            Color(red: 0.988, green: 0.982, blue: 0.970),
            Color(red: 0.955, green: 0.946, blue: 0.930)
        ],
        startPoint: .top, endPoint: .bottom
    )

    // `whiteGradient` — kept as token name for backward-compat.
    // In the light theme this becomes a DARK gradient used for primary CTAs / selected pills.
    static let whiteGradient = LinearGradient(
        colors: [
            Color(red: 0.14, green: 0.14, blue: 0.16),
            Color(red: 0.06, green: 0.06, blue: 0.08)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Silver gradient — subtle metallic sheen (works for light or accent use)
    static let silverGradient = LinearGradient(
        colors: [
            Color(red: 0.72, green: 0.73, blue: 0.78),
            Color(red: 0.40, green: 0.41, blue: 0.46)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Text
    static let ink = Color(red: 0.09, green: 0.09, blue: 0.12)
    static let inkSoft = Color(red: 0.42, green: 0.43, blue: 0.48)
    static let inkMuted = Color(red: 0.62, green: 0.63, blue: 0.68)

    // Primary dark accent (used for CTA backgrounds, selected states)
    static let accent = Color(red: 0.09, green: 0.09, blue: 0.12)
    static let accentSoft = Color(red: 0.28, green: 0.28, blue: 0.32)

    // Premium gold/amber — unchanged
    static let premiumGold = Color(red: 0.95, green: 0.68, blue: 0.18)
    static let premiumAmber = Color(red: 0.92, green: 0.50, blue: 0.10)

    // Macro palette — prominent gradient finish: crisp white highlight → rich pastel → saturated deep tone
    static let calorieOrange = Color(red: 0.97, green: 0.48, blue: 0.10)
    static let calorieBg = Color(red: 1.000, green: 0.965, blue: 0.905)
    static let calorieDeep = Color(red: 0.995, green: 0.760, blue: 0.520)

    static let proteinPurple = Color(red: 0.92, green: 0.28, blue: 0.45)
    static let proteinBg = Color(red: 1.000, green: 0.955, blue: 0.955)
    static let proteinDeep = Color(red: 0.995, green: 0.735, blue: 0.770)

    static let fatGreen = Color(red: 0.22, green: 0.50, blue: 0.92)
    static let fatBg = Color(red: 0.948, green: 0.965, blue: 1.000)
    static let fatDeep = Color(red: 0.660, green: 0.790, blue: 0.998)

    static let carbBlue = Color(red: 0.22, green: 0.60, blue: 0.36)
    static let carbBg = Color(red: 0.948, green: 0.990, blue: 0.948)
    static let carbDeep = Color(red: 0.640, green: 0.880, blue: 0.680)
    static let carbGreen = Color(red: 0.22, green: 0.62, blue: 0.34)

    static let summaryBg = Color(red: 0.96, green: 0.92, blue: 1.00)
    static let mealBg = Color(red: 0.92, green: 0.95, blue: 1.00)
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
            .shadow(color: Color.black.opacity(0.04), radius: 12, y: 6)
    }

    /// Full-screen gradient background (whitish cream).
    func screenBg() -> some View {
        self.background(Theme.bgGradient.ignoresSafeArea())
    }
}

/// Ambient backdrop: soft radial highlights over the cream gradient for depth.
struct AmbientBackdrop: View {
    var body: some View {
        ZStack {
            Theme.bgGradient.ignoresSafeArea()
            RadialGradient(
                colors: [Color.white.opacity(0.9), Color.clear],
                center: .topLeading,
                startRadius: 0, endRadius: 420
            )
            .blendMode(.plusLighter)
            .ignoresSafeArea()
            RadialGradient(
                colors: [Color(red: 0.98, green: 0.92, blue: 0.86).opacity(0.55), Color.clear],
                center: .bottomTrailing,
                startRadius: 0, endRadius: 520
            )
            .blendMode(.normal)
            .ignoresSafeArea()
        }
    }
}
