import Foundation
import SwiftData

enum DietGoal: String, Codable, CaseIterable, Identifiable {
    case lose = "Lose weight"
    case maintain = "Maintain"
    case gain = "Build muscle"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .lose: return "arrow.down.circle.fill"
        case .maintain: return "equal.circle.fill"
        case .gain: return "bolt.heart.fill"
        }
    }
    var emoji: String { symbol }
    var subtitle: String {
        switch self {
        case .lose: return "Gentle calorie deficit"
        case .maintain: return "Stay right where you are"
        case .gain: return "Fuel growth with protein"
        }
    }
}

enum Gender: String, Codable, CaseIterable, Identifiable {
    case male = "Male"
    case female = "Female"
    case other = "Other"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .male: return "figure.stand"
        case .female: return "figure.stand.dress"
        case .other: return "person.2.fill"
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary = "Mostly still"
    case light = "Lightly active"
    case moderate = "Active"
    case intense = "Very active"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .sedentary: return "sofa.fill"
        case .light: return "figure.walk"
        case .moderate: return "figure.run"
        case .intense: return "flame.fill"
        }
    }
    var emoji: String { symbol }
    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .light: return 1.375
        case .moderate: return 1.55
        case .intense: return 1.725
        }
    }
}

@Model
final class UserProfile {
    var id: UUID = UUID()
    var name: String = ""
    var goalRaw: String = DietGoal.maintain.rawValue
    var activityRaw: String = ActivityLevel.light.rawValue
    var calorieGoal: Double = 2000
    var proteinGoal: Double = 140
    var carbGoal: Double = 220
    var fatGoal: Double = 70
    var currentWeight: Double = 70
    var targetWeight: Double = 70
    var heightCm: Double = 170
    var age: Int = 28
    var genderRaw: String = Gender.male.rawValue
    var hasOnboarded: Bool = false
    var streak: Int = 0
    var lastLogDate: Date? = nil
    var isSignedInWithApple: Bool = false
    var appleUserEmail: String? = nil

    init() {}

    var goal: DietGoal {
        get { DietGoal(rawValue: goalRaw) ?? .maintain }
        set { goalRaw = newValue.rawValue }
    }
    var activity: ActivityLevel {
        get { ActivityLevel(rawValue: activityRaw) ?? .light }
        set { activityRaw = newValue.rawValue }
    }
    var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .male }
        set { genderRaw = newValue.rawValue }
    }

    func recalcTargets() {
        // Mifflin-St Jeor BMR (assume unisex average)
        let genderOffset: Double = gender == .female ? -161 : (gender == .male ? 5 : -78)
        let bmr = 10 * currentWeight + 6.25 * heightCm - 5 * Double(age) + genderOffset
        let base = bmr * activity.multiplier
        let adjusted: Double
        switch goal {
        case .lose: adjusted = base - 500
        case .maintain: adjusted = base
        case .gain: adjusted = base + 350
        }
        calorieGoal = (adjusted / 10).rounded() * 10
        proteinGoal = ((calorieGoal * (goal == .gain ? 0.30 : 0.25)) / 4 / 5).rounded() * 5
        fatGoal = ((calorieGoal * 0.30) / 9 / 5).rounded() * 5
        carbGoal = ((calorieGoal - proteinGoal * 4 - fatGoal * 9) / 4 / 5).rounded() * 5
    }
}
