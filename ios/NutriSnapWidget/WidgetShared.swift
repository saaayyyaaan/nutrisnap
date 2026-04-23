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
    static let ink = Color(red: 0.97, green: 0.97, blue: 0.98)
    static let inkSoft = Color(red: 0.64, green: 0.65, blue: 0.70)
    static let hairline = Color.white.opacity(0.10)

    static let bg = LinearGradient(
        stops: [
            .init(color: Color(red: 0.03, green: 0.03, blue: 0.04), location: 0.00),
            .init(color: Color(red: 0.08, green: 0.08, blue: 0.10), location: 0.55),
            .init(color: Color(red: 0.13, green: 0.13, blue: 0.16), location: 1.00)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let calorieGradient = LinearGradient(
        colors: [Color(red: 0.55, green: 0.26, blue: 0.06), Color(red: 0.28, green: 0.11, blue: 0.02)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let proteinGradient = LinearGradient(
        colors: [Color(red: 0.56, green: 0.14, blue: 0.24), Color(red: 0.26, green: 0.05, blue: 0.11)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let carbGradient = LinearGradient(
        colors: [Color(red: 0.09, green: 0.38, blue: 0.22), Color(red: 0.03, green: 0.18, blue: 0.10)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let fatGradient = LinearGradient(
        colors: [Color(red: 0.10, green: 0.26, blue: 0.54), Color(red: 0.04, green: 0.10, blue: 0.28)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let streakGradient = LinearGradient(
        colors: [Color(red: 0.55, green: 0.30, blue: 0.05), Color(red: 0.22, green: 0.09, blue: 0.02)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let premiumAmber = Color(red: 1.00, green: 0.75, blue: 0.30)
    static let calorieOrange = Color(red: 1.00, green: 0.62, blue: 0.25)
    static let proteinPink = Color(red: 1.00, green: 0.45, blue: 0.58)
    static let carbGreen = Color(red: 0.40, green: 0.90, blue: 0.58)
    static let fatBlue = Color(red: 0.45, green: 0.74, blue: 1.00)
}
