import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
final class NutriSnapStore {
    var profile: UserProfile
    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        let desc = FetchDescriptor<UserProfile>()
        if let existing = try? context.fetch(desc).first {
            self.profile = existing
        } else {
            let new = UserProfile()
            new.recalcTargets()
            context.insert(new)
            self.profile = new
        }
    }

    func saveProfile() {
        profile.recalcTargets()
        try? context.save()
        refreshWidgetSnapshot()
    }

    func addMeal(_ meal: Meal) {
        context.insert(meal)
        bumpStreak()
        try? context.save()
        refreshWidgetSnapshot()
    }

    func delete(_ meal: Meal) {
        context.delete(meal)
        try? context.save()
        refreshWidgetSnapshot()
    }

    func logWeight(_ kg: Double, date: Date = .now) {
        let entry = WeightEntry(date: date, weight: kg)
        context.insert(entry)
        profile.currentWeight = kg
        try? context.save()
        refreshWidgetSnapshot()
    }

    func refreshWidgetSnapshot() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        var d = FetchDescriptor<Meal>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        d.fetchLimit = 200
        let meals = (try? context.fetch(d)) ?? []
        let today_meals = meals.filter { cal.isDate($0.createdAt, inSameDayAs: today) }
        let totals = today_meals.reduce((0.0, 0.0, 0.0, 0.0)) { acc, m in
            (acc.0 + m.calories, acc.1 + m.protein, acc.2 + m.carbs, acc.3 + m.fat)
        }
        let last = today_meals.first ?? meals.first
        let snap = WidgetSnapshot(
            calories: totals.0, calorieGoal: profile.calorieGoal,
            protein: totals.1, proteinGoal: profile.proteinGoal,
            carbs: totals.2, carbGoal: profile.carbGoal,
            fat: totals.3, fatGoal: profile.fatGoal,
            streak: profile.streak,
            mealsLogged: today_meals.count,
            lastMealName: last?.name ?? "No meals yet",
            lastMealCalories: last?.calories ?? 0,
            updatedAt: .now
        )
        WidgetDataStore.save(snap)
    }

    func deleteAllData() {
        do {
            try context.delete(model: Meal.self)
            try context.delete(model: WeightEntry.self)
        } catch {}
        profile.name = ""
        profile.streak = 0
        profile.lastLogDate = nil
        profile.isSignedInWithApple = false
        profile.appleUserEmail = nil
        profile.hasOnboarded = false
        try? context.save()
        refreshWidgetSnapshot()
    }

    private func bumpStreak() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        if let last = profile.lastLogDate {
            let lastDay = cal.startOfDay(for: last)
            let days = cal.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if days == 1 { profile.streak += 1 }
            else if days > 1 { profile.streak = 1 }
        } else {
            profile.streak = 1
        }
        profile.lastLogDate = .now
    }
}
