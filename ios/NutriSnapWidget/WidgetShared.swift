import Foundation
import SwiftUI
import WidgetKit

nonisolated struct WidgetSnapshot: Codable, Sendable {
    var calories: Double
    var calorieGoal: Double
    var protein: Double
    var proteinGoal: Double
    var carbs: Double
    var carbGoal: Double
    var fat: Double
    var fatGoal: Double
    var streak: Int
    var mealsLogged: Int
    var lastMealName: String
    var lastMealCalories: Double
    var updatedAt: Date

    static let empty = WidgetSnapshot(
        calories: 0, calorieGoal: 2000,
        protein: 0, proteinGoal: 140,
        carbs: 0, carbGoal: 220,
        fat: 0, fatGoal: 70,
        streak: 0, mealsLogged: 0,
        lastMealName: "No meals yet",
        lastMealCalories: 0,
        updatedAt: .now
    )

    static let sample = WidgetSnapshot(
        calories: 1420, calorieGoal: 2240,
        protein: 92, proteinGoal: 140,
        carbs: 168, carbGoal: 250,
        fat: 52, fatGoal: 75,
        streak: 6, mealsLogged: 3,
        lastMealName: "Grilled Chicken",
        lastMealCalories: 380,
        updatedAt: .now
    )
}

nonisolated enum WidgetDataStore {
    static let appGroup = "group.app.nutrisnap.p9uydpsuc1a9z72uadlmy"
    private static let key = "widget.snapshot.v1"

    static func load() -> WidgetSnapshot {
        guard let d = UserDefaults(suiteName: appGroup),
              let data = d.data(forKey: key),
              let snap = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
        else { return .empty }
        return snap
    }
}

nonisolated struct SnapshotEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

nonisolated struct SnapshotProvider: TimelineProvider {
    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: .now, snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        let snap = context.isPreview ? .sample : WidgetDataStore.load()
        completion(SnapshotEntry(date: .now, snapshot: snap))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let snap = WidgetDataStore.load()
        let entry = SnapshotEntry(date: .now, snapshot: snap)
        let next = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Theme (mirrors app theme, defined locally so widget compiles standalone)

enum WTheme {
    // Text — dark ink on cream/white, matches the in-app theme
    static let ink = Color(red: 0.09, green: 0.09, blue: 0.12)
    static let inkSoft = Color(red: 0.42, green: 0.43, blue: 0.48)
    static let hairline = Color.black.opacity(0.07)

    // Soft cream → white background, matching the app's screen background
    static let bg = LinearGradient(
        stops: [
            .init(color: Color(red: 1.000, green: 0.998, blue: 0.992), location: 0.00),
            .init(color: Color(red: 0.985, green: 0.980, blue: 0.970), location: 0.55),
            .init(color: Color(red: 0.968, green: 0.960, blue: 0.946), location: 1.00)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Macro tile gradients — soft pastel highlight → richer pastel, matching the macro cards in-app
    static let calorieGradient = LinearGradient(
        colors: [Color(red: 1.000, green: 0.948, blue: 0.880), Color(red: 0.998, green: 0.860, blue: 0.700)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let proteinGradient = LinearGradient(
        colors: [Color(red: 1.000, green: 0.920, blue: 0.930), Color(red: 0.998, green: 0.820, blue: 0.850)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let carbGradient = LinearGradient(
        colors: [Color(red: 0.940, green: 0.985, blue: 0.940), Color(red: 0.830, green: 0.948, blue: 0.855)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let fatGradient = LinearGradient(
        colors: [Color(red: 0.930, green: 0.948, blue: 1.000), Color(red: 0.820, green: 0.880, blue: 0.998)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Streak — warm champagne → amber gold, matching the premium gradient feel
    static let streakGradient = LinearGradient(
        stops: [
            .init(color: Color(red: 1.000, green: 0.985, blue: 0.930), location: 0.00),
            .init(color: Color(red: 0.985, green: 0.915, blue: 0.740), location: 0.55),
            .init(color: Color(red: 0.935, green: 0.820, blue: 0.540), location: 1.00)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // Accents — same hues as in-app Theme
    static let premiumAmber = Color(red: 0.92, green: 0.50, blue: 0.10)
    static let calorieOrange = Color(red: 0.97, green: 0.48, blue: 0.10)
    static let proteinPink = Color(red: 0.92, green: 0.28, blue: 0.45)
    static let carbGreen = Color(red: 0.22, green: 0.62, blue: 0.34)
    static let fatBlue = Color(red: 0.22, green: 0.50, blue: 0.92)
}
