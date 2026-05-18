
import SwiftUI
import SwiftData

@main
struct FitRecipesApp: App {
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
            
            // Initialize sample data on first launch
            let context = container.mainContext
            let descriptor = FetchDescriptor<User>()
            let existingUsers = try context.fetch(descriptor)
            
            if existingUsers.isEmpty {
                SampleDataGenerator.generateSampleData(context: context)
            }
            
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
