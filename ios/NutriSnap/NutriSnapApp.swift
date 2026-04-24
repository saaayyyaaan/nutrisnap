import SwiftUI
import SwiftData
import RevenueCat

@main
struct NutriSnapApp: App {
    @State private var storeVM = StoreViewModel()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Meal.self, UserProfile.self, WeightEntry.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    init() {
        #if DEBUG
        Purchases.logLevel = .debug
        let key = Config.EXPO_PUBLIC_REVENUECAT_TEST_API_KEY.isEmpty
            ? Config.EXPO_PUBLIC_REVENUECAT_IOS_API_KEY
            : Config.EXPO_PUBLIC_REVENUECAT_TEST_API_KEY
        Purchases.configure(withAPIKey: key)
        #else
        Purchases.configure(withAPIKey: Config.EXPO_PUBLIC_REVENUECAT_IOS_API_KEY)
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .tint(Theme.accent)
                .preferredColorScheme(.light)
                .environment(storeVM)
        }
        .modelContainer(sharedModelContainer)
    }
}
