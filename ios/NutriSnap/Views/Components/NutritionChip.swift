import SwiftUI

struct NutritionChip: View {
    enum Kind { case calories, protein, fat, carbs, fiber, sugar, sodium }
    let kind: Kind
    let value: String

    var icon: String {
        switch kind {
        case .calories: return "flame.fill"
        case .protein: return "bolt.fill"
        case .fat: return "drop.fill"
        case .carbs: return "leaf.fill"
        case .fiber: return "scribble"
        case .sugar: return "cube.fill"
        case .sodium: return "sparkles"
        }
    }
    var fg: Color {
        switch kind {
        case .calories: return Theme.calorieOrange
        case .protein: return Theme.proteinPurple
        case .fat: return Theme.fatGreen
        case .carbs: return Theme.carbBlue
        case .fiber: return Theme.fatGreen
        case .sugar: return Theme.calorieOrange
        case .sodium: return Theme.proteinPurple
        }
    }
    var bg: Color {
        switch kind {
        case .calories: return Theme.calorieBg
        case .protein: return Theme.proteinBg
        case .fat: return Theme.fatBg
        case .carbs: return Theme.carbBg
        case .fiber: return Theme.fatBg
        case .sugar: return Theme.calorieBg
        case .sodium: return Theme.proteinBg
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            ZStack {
                Circle().fill(fg.opacity(0.2))
                Image(systemName: icon)
                    .font(AppFont.body(10, weight: .bold))
                    .foregroundStyle(fg)
            }
            .frame(width: 22, height: 22)

            Text(value)
                .font(AppFont.heading(22, weight: .bold))
                .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(bg, in: .capsule)
    }
}

struct SectionBadge: View {
    let icon: String
    let title: String
    let color: Color
    let bg: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(AppFont.body(12, weight: .bold))
            Text(title)
                .font(AppFont.body(14, weight: .semibold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(bg, in: .capsule)
    }
}

struct ProgressBarRow: View {
    let label: String
    let percent: Double
    let color: Color
    let emphasized: Bool

    var body: some View {
        HStack(spacing: 10) {
            Text(label)
                .font(AppFont.body(13))
                .foregroundStyle(emphasized ? Theme.ink : Theme.inkSoft)
                .frame(width: 30, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.inkSoft.opacity(0.12))
                    Capsule()
                        .fill(color)
                        .frame(width: max(6, geo.size.width * min(max(percent, 0), 1)))
                }
            }
            .frame(height: 10)
            Text("\(Int(percent * 100))%")
                .font(AppFont.body(13))
                .foregroundStyle(emphasized ? Theme.ink : Theme.inkSoft)
                .frame(width: 44, alignment: .trailing)
                .monospacedDigit()
        }
    }
}
