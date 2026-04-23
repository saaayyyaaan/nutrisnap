import Foundation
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
        lastMealName: "Grilled Chicken Breast",
        lastMealCalories: 380,
        updatedAt: .now
    )
}

nonisolated enum WidgetDataStore {
    static let appGroup = "group.app.nutrisnap.p9uydpsuc1a9z72uadlmy"
    private static let key = "widget.snapshot.v1"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroup)
    }

    static func save(_ snapshot: WidgetSnapshot) {
        guard let d = defaults,
              let data = try? JSONEncoder().encode(snapshot) else { return }
        d.set(data, forKey: key)
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func load() -> WidgetSnapshot {
        guard let d = defaults,
              let data = d.data(forKey: key),
              let snap = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
        else { return .empty }
        return snap
    }
}
