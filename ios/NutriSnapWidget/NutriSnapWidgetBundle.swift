import WidgetKit
import SwiftUI

@main
struct NutriSnapWidgetBundle: WidgetBundle {
    var body: some Widget {
        CaloriesWidget()
        MacrosWidget()
        StreakWidget()
        QuickLogWidget()
    }
}
