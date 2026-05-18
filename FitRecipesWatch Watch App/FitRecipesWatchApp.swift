import SwiftUI
import SwiftData

@main
struct FitRecipesWatch_App: App {
    
    // Force the ConnectivityManager to initialize immediately when the app launches
    private let connectivity = ConnectivityManager.shared
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            User.self,
            Recipe.self,
            SavedRecipe.self,
            Comment.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // Demo Data Fallback: Ensures the Watch UI is never empty for new users/demos
            let context = container.mainContext
            let descriptor = FetchDescriptor<Recipe>()
            let count = try? context.fetchCount(descriptor)
            
            if count == 0 {
                let demoRecipe = Recipe(
                    recipeID: 999,
                    title: "Demo Protein Oats",
                    description: "Watch Demo",
                    calories: 350,
                    protein: 25,
                    carbs: 40,
                    fat: 6,
                    ingredients: ["1 cup Oats", "1 scoop Whey", "1/2 cup Berries"],
                    instructions: [],
                    dietTypes: ["High Protein"]
                )
                context.insert(demoRecipe)
            }
            
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            WatchSavedView()
                .onAppear {
                    // Inject the SwiftData context into the ConnectivityManager
                    // This allows the Watch to save recipes received from the iPhone
                    ConnectivityManager.shared.modelContext = sharedModelContainer.mainContext
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
