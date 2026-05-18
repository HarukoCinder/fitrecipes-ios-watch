
import Foundation
import SwiftData
import SwiftUI

@MainActor
class RecipeViewModel: ObservableObject {
    @Published var featuredRecipes: [APIRecipe] = []
    @Published var searchResults: [APIRecipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let api = RecipeAPIService.shared
    
    // Load featured recipes for home screen
    func loadFeaturedRecipes() async {
        isLoading = true
        errorMessage = nil
        
        do {
            featuredRecipes = try await api.searchRecipes()
            isLoading = false
        } catch {
            errorMessage = "Failed to load recipes: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    // Search recipes with filters
    func searchRecipes(query: String? = nil, diet: String? = nil, minProtein: Int? = nil) async {
        isLoading = true
        errorMessage = nil
        
        do {
            searchResults = try await api.searchRecipes(query: query, diet: diet, minProtein: minProtein)
            isLoading = false
        } catch {
            errorMessage = "Search failed: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    // Convert API recipe to SwiftData model
    func saveRecipe(_ apiRecipe: APIRecipe, context: ModelContext) {
        let recipe = Recipe(
            recipeID: apiRecipe.id,
            title: apiRecipe.title,
            description: "Delicious recipe",
            calories: Int(apiRecipe.nutrition.calories),
            protein: Double(apiRecipe.nutrition.protein.replacingOccurrences(of: "g", with: "")) ?? 0,
            carbs: Double(apiRecipe.nutrition.carbs.replacingOccurrences(of: "g", with: "")) ?? 0,
            fat: Double(apiRecipe.nutrition.fat.replacingOccurrences(of: "g", with: "")) ?? 0,
            fiber: Double(apiRecipe.nutrition.fiber.replacingOccurrences(of: "g", with: "")) ?? 0,
            prepTime: apiRecipe.readyInMinutes,
            cookTime: 0,
            servings: apiRecipe.servings,
            ingredients: apiRecipe.extendedIngredients.map { $0.original },
            instructions: apiRecipe.analyzedInstructions.first?.steps.map { $0.step } ?? [],
            dietTypes: apiRecipe.diets,
            imageURL: apiRecipe.image
        )
        
        context.insert(recipe)
    }
}
