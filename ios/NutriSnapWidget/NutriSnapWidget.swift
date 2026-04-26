import WidgetKit
import SwiftUI

// MARK: - Calories widget (small + medium)

struct CaloriesWidget: Widget {
    let kind: String = "NutriSnapCalories"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            CaloriesWidgetView(entry: entry)
                .containerBackground(for: .widget) { WTheme.bg }
        }
        .configurationDisplayName("Calories")
        .description("Track today's calories against your goal.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct CaloriesWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SnapshotEntry

    var body: some View {
        switch family {
        case .systemMedium: medium
        default: small
        }
    }

    private var pct: Double {
        entry.snapshot.calorieGoal > 0
            ? min(entry.snapshot.calories / entry.snapshot.calorieGoal, 1)
            : 0
    }
    private var remaining: Int {
        max(0, Int(entry.snapshot.calorieGoal - entry.snapshot.calories))
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(WTheme.calorieOrange)
                Text("CALORIES")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(0.8)
                    .foregroundStyle(WTheme.calorieOrange.opacity(0.9))
            }
            Spacer(minLength: 0)
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text("\(Int(entry.snapshot.calories))")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundStyle(WTheme.ink)
                Text("/\(Int(entry.snapshot.calorieGoal))")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(WTheme.inkSoft)
            }
            ringBar
            Text("\(remaining) kcal left")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(WTheme.inkSoft)
        }
    }

    private var medium: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(WTheme.calorieOrange)
                    Text("CALORIES EATEN")
                        .font(.system(size: 10, weight: .heavy))
                        .tracking(0.8)
                        .foregroundStyle(WTheme.calorieOrange.opacity(0.9))
                }
                HStack(alignment: .lastTextBaseline, spacing: 3) {
                    Text("\(Int(entry.snapshot.calories))")
                        .font(.system(size: 40, weight: .heavy, design: .rounded))
                        .foregroundStyle(WTheme.ink)
                    Text("/\(Int(entry.snapshot.calorieGoal))")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(WTheme.inkSoft)
                }
                Text("\(remaining) kcal left today")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(WTheme.inkSoft)
                Spacer(minLength: 2)
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(WTheme.premiumAmber)
                    Text("\(entry.snapshot.streak) day streak")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(WTheme.ink)
                }
                .padding(.horizontal, 9).padding(.vertical, 4)
                .background(Color.black.opacity(0.05), in: .capsule)
                .overlay(Capsule().stroke(WTheme.hairline, lineWidth: 0.6))
            }
            Spacer(minLength: 0)
            ZStack {
                Circle()
                    .stroke(Color.black.opacity(0.07), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: pct)
                    .stroke(
                        LinearGradient(colors: [WTheme.premiumAmber, WTheme.calorieOrange],
                                       startPoint: .top, endPoint: .bottom),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                VStack(spacing: -1) {
                    Text("\(Int(pct * 100))%")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundStyle(WTheme.ink)
                    Text("of goal")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(WTheme.inkSoft)
                }
            }
            .frame(width: 92, height: 92)
        }
    }

    private var ringBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.black.opacity(0.07))
                Capsule()
                    .fill(LinearGradient(colors: [WTheme.premiumAmber, WTheme.calorieOrange],
                                          startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(6, geo.size.width * pct))
            }
        }
        .frame(height: 6)
    }
}

// MARK: - Macros widget (medium + large)

struct MacrosWidget: Widget {
    let kind: String = "NutriSnapMacros"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            MacrosWidgetView(entry: entry)
                .containerBackground(for: .widget) { WTheme.bg }
        }
        .configurationDisplayName("Macros")
        .description("Protein, carbs, and fat at a glance.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct MacrosWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SnapshotEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("MACROS")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(0.9)
                    .foregroundStyle(WTheme.inkSoft)
                Spacer()
                Text("\(Int(entry.snapshot.calories)) kcal")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(WTheme.ink)
            }

            HStack(spacing: 8) {
                macroTile(title: "Protein", value: entry.snapshot.protein, goal: entry.snapshot.proteinGoal,
                          icon: "bolt.heart.fill", color: WTheme.proteinPink, bg: WTheme.proteinGradient)
                macroTile(title: "Carbs", value: entry.snapshot.carbs, goal: entry.snapshot.carbGoal,
                          icon: "leaf.fill", color: WTheme.carbGreen, bg: WTheme.carbGradient)
                macroTile(title: "Fat", value: entry.snapshot.fat, goal: entry.snapshot.fatGoal,
                          icon: "drop.fill", color: WTheme.fatBlue, bg: WTheme.fatGradient)
            }

            if family == .systemLarge {
                Spacer(minLength: 4)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("TODAY")
                            .font(.system(size: 10, weight: .heavy))
                            .tracking(0.9)
                            .foregroundStyle(WTheme.inkSoft)
                        Spacer()
                        Text("\(entry.snapshot.mealsLogged) \(entry.snapshot.mealsLogged == 1 ? "meal" : "meals")")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(WTheme.inkSoft)
                    }
                    progressRow(label: "Calories", value: entry.snapshot.calories, goal: entry.snapshot.calorieGoal,
                                color: WTheme.calorieOrange)
                    progressRow(label: "Protein", value: entry.snapshot.protein, goal: entry.snapshot.proteinGoal,
                                color: WTheme.proteinPink, unit: "g")
                    progressRow(label: "Carbs", value: entry.snapshot.carbs, goal: entry.snapshot.carbGoal,
                                color: WTheme.carbGreen, unit: "g")
                    progressRow(label: "Fat", value: entry.snapshot.fat, goal: entry.snapshot.fatGoal,
                                color: WTheme.fatBlue, unit: "g")
                }
                .padding(12)
                .background(Color.black.opacity(0.035), in: .rect(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(WTheme.hairline, lineWidth: 0.6))
            }
        }
    }

    @ViewBuilder
    private func macroTile(title: String, value: Double, goal: Double, icon: String, color: Color, bg: LinearGradient) -> some View {
        let pct = goal > 0 ? min(value / goal, 1) : 0
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(color)
                Text(title.uppercased())
                    .font(.system(size: 9, weight: .heavy))
                    .tracking(0.5)
                    .foregroundStyle(color.opacity(0.95))
            }
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text("\(Int(value))")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundStyle(WTheme.ink)
                Text("/\(Int(goal))g")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(WTheme.inkSoft)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.black.opacity(0.08))
                    Capsule().fill(color)
                        .frame(width: max(4, geo.size.width * pct))
                }
            }
            .frame(height: 4)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(bg, in: .rect(cornerRadius: 14))
        .overlay(
            LinearGradient(
                colors: [Color.white.opacity(0.55), Color.white.opacity(0.0)],
                startPoint: .top, endPoint: .center
            )
            .blendMode(.plusLighter)
            .clipShape(.rect(cornerRadius: 14))
            .allowsHitTesting(false)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.7), color.opacity(0.28)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
        )
    }

    @ViewBuilder
    private func progressRow(label: String, value: Double, goal: Double, color: Color, unit: String = "") -> some View {
        let pct = goal > 0 ? min(value / goal, 1) : 0
        HStack(spacing: 10) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(WTheme.inkSoft)
                .frame(width: 58, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.black.opacity(0.08))
                    Capsule().fill(color)
                        .frame(width: max(4, geo.size.width * pct))
                }
            }
            .frame(height: 5)
            Text("\(Int(value))\(unit)/\(Int(goal))\(unit)")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(WTheme.ink)
                .frame(width: 72, alignment: .trailing)
        }
    }
}

// MARK: - Streak widget (small)

struct StreakWidget: Widget {
    let kind: String = "NutriSnapStreak"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            StreakWidgetView(entry: entry)
                .containerBackground(for: .widget) { WTheme.streakGradient }
        }
        .configurationDisplayName("Streak")
        .description("Keep your NutriSnap streak alive.")
        .supportedFamilies([.systemSmall])
    }
}

struct StreakWidgetView: View {
    let entry: SnapshotEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("STREAK")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(0.9)
                    .foregroundStyle(WTheme.premiumAmber.opacity(0.95))
                Spacer()
                Image(systemName: "flame.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(WTheme.premiumAmber)
            }
            Spacer(minLength: 0)
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text("\(entry.snapshot.streak)")
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .foregroundStyle(WTheme.ink)
                Text(entry.snapshot.streak == 1 ? "day" : "days")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(WTheme.inkSoft)
            }
            Text(entry.snapshot.mealsLogged > 0
                 ? "\(entry.snapshot.mealsLogged) logged today"
                 : "Log a meal to keep it going")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(WTheme.inkSoft)
                .lineLimit(2)
        }
    }
}

// MARK: - Quick log widget (small)

struct QuickLogWidget: Widget {
    let kind: String = "NutriSnapQuickLog"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            QuickLogWidgetView(entry: entry)
                .containerBackground(for: .widget) { WTheme.bg }
        }
        .configurationDisplayName("Quick Snap")
        .description("Jump straight into snapping your next meal.")
        .supportedFamilies([.systemSmall])
    }
}

struct QuickLogWidgetView: View {
    let entry: SnapshotEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color(red: 0.14, green: 0.14, blue: 0.16), Color(red: 0.06, green: 0.06, blue: 0.08)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 28, height: 28)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                }
                Text("SNAP")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(0.9)
                    .foregroundStyle(WTheme.ink)
            }
            Spacer(minLength: 0)
            Text("Tap to log\nyour meal")
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .foregroundStyle(WTheme.ink)
                .lineSpacing(-2)
            Text("AI-powered nutrition")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(WTheme.inkSoft)
            Spacer(minLength: 0)
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(WTheme.calorieOrange)
                Text("\(Int(entry.snapshot.calories)) kcal today")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(WTheme.ink)
            }
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(Color.black.opacity(0.05), in: .capsule)
            .overlay(Capsule().stroke(WTheme.hairline, lineWidth: 0.6))
        }
    }
}
