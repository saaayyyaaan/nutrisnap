import Foundation
import SwiftData

@Model
final class Meal {
    var id: UUID = UUID()
    var name: String = ""
    var emoji: String = "🍽️"
    var createdAt: Date = Date()
    var calories: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    var fiber: Double = 0
    var sugar: Double = 0
    var sodium: Double = 0
    var saturatedFat: Double = 0
    var potassium: Double = 0
    var servingSize: String = ""
    var ingredientsRaw: String = ""
    var insight: String = ""
    var imageData: Data? = nil

    init(name: String, emoji: String = "🍽️", createdAt: Date = .now,
         calories: Double = 0, protein: Double = 0, carbs: Double = 0, fat: Double = 0,
         fiber: Double = 0, sugar: Double = 0, sodium: Double = 0,
         saturatedFat: Double = 0, potassium: Double = 0,
         servingSize: String = "", ingredients: [String] = [],
         insight: String = "", imageData: Data? = nil) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.createdAt = createdAt
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.fiber = fiber
        self.sugar = sugar
        self.sodium = sodium
        self.saturatedFat = saturatedFat
        self.potassium = potassium
        self.servingSize = servingSize
        self.ingredientsRaw = ingredients.joined(separator: "|")
        self.insight = insight
        self.imageData = imageData
    }

    var ingredients: [String] {
        ingredientsRaw.split(separator: "|").map(String.init)
    }
}
