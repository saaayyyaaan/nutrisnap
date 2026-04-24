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

    // ——— Pure white screen background ———
    static let bgGradient = LinearGradient(
        colors: [Color.white, Color.white],
        startPoint: .top,
        endPoint: .bottom
    )

    // Card surface gradient — soft white → off-white
    static let cardGradient = LinearGradient(
        colors: [
            Color(red: 1.00, green: 0.998, blue: 0.992),
            Color(red: 0.968, green: 0.960, blue: 0.946)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Option / pill surface gradient — slightly warmer & a touch more prominent
    static let optionGradient = LinearGradient(
        colors: [
            Color(red: 0.972, green: 0.962, blue: 0.945),
            Color(red: 0.918, green: 0.906, blue: 0.886)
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
    static let calorieBg = Color(red: 1.000, green: 0.880, blue: 0.720)
    static let calorieDeep = Color(red: 0.985, green: 0.680, blue: 0.400)

    static let proteinPurple = Color(red: 0.92, green: 0.28, blue: 0.45)
    static let proteinBg = Color(red: 1.000, green: 0.850, blue: 0.865)
    static let proteinDeep = Color(red: 0.985, green: 0.670, blue: 0.710)

    static let fatGreen = Color(red: 0.22, green: 0.50, blue: 0.92)
    static let fatBg = Color(red: 0.850, green: 0.895, blue: 1.000)
    static let fatDeep = Color(red: 0.620, green: 0.740, blue: 0.995)

    static let carbBlue = Color(red: 0.22, green: 0.60, blue: 0.36)
    static let carbBg = Color(red: 0.855, green: 0.960, blue: 0.870)
    static let carbDeep = Color(red: 0.640, green: 0.900, blue: 0.715)
    static let carbGreen = Color(red: 0.22, green: 0.62, blue: 0.34)

    static let summaryBg = Color(red: 0.96, green: 0.92, blue: 1.00)
    static let mealBg = Color(red: 0.92, green: 0.95, blue: 1.00)

    // ——— Silver / pearl gloss gradient (matches nutrition card sheen) ———
    static let silverGlossGradient = LinearGradient(
        colors: [
            Color(red: 0.988, green: 0.990, blue: 0.996),
            Color(red: 0.905, green: 0.912, blue: 0.928),
            Color(red: 0.860, green: 0.870, blue: 0.892)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let silverGlossAccent = Color(red: 0.52, green: 0.56, blue: 0.66)

    // Warm pearl variant — a touch of cream warmth, still neutral
    static let pearlGlossGradient = LinearGradient(
        colors: [
            Color(red: 0.995, green: 0.992, blue: 0.985),
            Color(red: 0.930, green: 0.928, blue: 0.928),
            Color(red: 0.880, green: 0.878, blue: 0.882)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // ——— Gold gloss gradient (champagne white → warm gold) ———
    static let goldGlossGradient = LinearGradient(
        colors: [
            Color(red: 1.000, green: 0.985, blue: 0.930),
            Color(red: 0.985, green: 0.915, blue: 0.740),
            Color(red: 0.935, green: 0.820, blue: 0.540)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let goldGlossAccent = Color(red: 0.82, green: 0.62, blue: 0.22)
}

/// Glossy pearl/silver card background — matches the nutrition macro card sheen
/// Use `.background(Theme.glossy(...), in: .rect(...))` is not possible, so use
/// the `.glossyCard(...)` modifier instead.
extension View {
    /// Apply the nutrition-style glossy gradient as the background of this view.
    /// Mirrors the sheen used on BigMacro cards (highlight + radial glint + stroke).
    func glossyCard(
        cornerRadius: CGFloat = 22,
        gradient: LinearGradient = Theme.silverGlossGradient,
        accent: Color = Theme.silverGlossAccent,
        highlightOpacity: Double = 0.30,
        shadowOpacity: Double = 0.08,
        shadowRadius: CGFloat = 10
    ) -> some View {
        self
            .background(
                ZStack {
                    gradient
                    LinearGradient(
                        colors: [
                            Color.white.opacity(highlightOpacity),
                            Color.white.opacity(0.0),
                            Color.black.opacity(0.06)
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                    .blendMode(.plusLighter)
                    RadialGradient(
                        colors: [Color.white.opacity(highlightOpacity + 0.05), .clear],
                        center: .init(x: 0.2, y: 0.1), startRadius: 0, endRadius: 160
                    )
                    .blendMode(.plusLighter)
                }
                .clipShape(.rect(cornerRadius: cornerRadius, style: .continuous))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.55), accent.opacity(0.22)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(shadowOpacity), radius: shadowRadius, y: 4)
    }

    /// Plain white card: soft white gradient with a subtle glossy white highlight, hairline border, gentle shadow.
    func plainWhiteCard(cornerRadius: CGFloat = 22) -> some View {
        self
            .background(
                ZStack {
                    Theme.cardGradient
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.55),
                            Color.white.opacity(0.0)
                        ],
                        startPoint: .top, endPoint: .center
                    )
                    .blendMode(.plusLighter)
                    RadialGradient(
                        colors: [Color.white.opacity(0.35), .clear],
                        center: .init(x: 0.18, y: 0.08), startRadius: 0, endRadius: 180
                    )
                    .blendMode(.plusLighter)
                }
                .clipShape(.rect(cornerRadius: cornerRadius, style: .continuous))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.5), Theme.hairline],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.05), radius: 10, y: 4)
    }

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

/// Ambient backdrop: pure white background across all screens.
struct AmbientBackdrop: View {
    var body: some View {
        Color.white.ignoresSafeArea()
    }
}
