import SwiftUI
import SwiftData

struct WatchSavedView: View {
    // This fetches data from the WATCH's local storage
    @Query var recipes: [Recipe]
    
    var body: some View {
        NavigationStack {
            List {
                if recipes.isEmpty {
                    Text("No saved recipes")
                        .foregroundColor(.gray)
                } else {
                    ForEach(recipes) { recipe in
                        // Navigation Link to the Detail View
                        NavigationLink(value: recipe) {
                            VStack(alignment: .leading) {
                                Text(recipe.title)
                                    .font(.headline)
                                    .lineLimit(2)
                                Text("\(Int(recipe.protein))g Protein")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("FitRecipes")
            .navigationDestination(for: Recipe.self) { recipe in
                WatchIngredientView(recipe: recipe)
            }
        }
    }
}
