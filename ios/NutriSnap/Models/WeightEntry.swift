import Foundation
import SwiftData

@Model
final class WeightEntry {
    var id: UUID = UUID()
    var date: Date = Date()
    var weight: Double = 0

    init(date: Date = .now, weight: Double) {
        self.id = UUID()
        self.date = date
        self.weight = weight
    }
}
