import Foundation

class RecipeAPIService {
    static let shared = RecipeAPIService()
    private let useMockData = true  // GitHub-safe default: run with bundled mock data instead of requiring an API key
    
    func searchRecipes(query: String? = nil, diet: String? = nil, minProtein: Int? = nil) async throws -> [APIRecipe] {
        // Mock Data Check
        if useMockData {
            return try await MockRecipeAPI.shared.searchRecipes(
                query: query,
                diet: diet,
                minProtein: minProtein
            )
        }
        
        // Build the URL
        var urlString = "\(APIConfig.baseURL)/recipes/complexSearch"
        urlString += "?apiKey=\(APIConfig.apiKey)"
        urlString += "&number=10"
        urlString += "&addRecipeNutrition=true"
        urlString += "&addRecipeInformation=true"
        urlString += "&fillIngredients=true"
        
        if let query = query, !query.isEmpty {
            urlString += "&query=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        }
        if let diet = diet, !diet.isEmpty {
            urlString += "&diet=\(diet)"
        }
        if let minProtein = minProtein {
            urlString += "&minProtein=\(minProtein)"
        }
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        // Fetch Data
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // Check response
        if let httpResponse = response as? HTTPURLResponse {
            if let quotaUsed = httpResponse.value(forHTTPHeaderField: "X-API-Quota-Used") {
                print("API Quota Used: \(quotaUsed)")
            }
            
            if httpResponse.statusCode != 200 {
                print("API Error: \(httpResponse.statusCode)")
                throw URLError(.badServerResponse)
            }
        }
        
        // Decode and Convert
        let apiResponse = try JSONDecoder().decode(SpoonacularResponse.self, from: data)
        return convertToAPIRecipes(apiResponse.results)
    }

    // This helper function safely converts the raw API data
    private func convertToAPIRecipes(_ spoonacularRecipes: [SpoonacularRecipe]) -> [APIRecipe] {
        return spoonacularRecipes.map { spoonRecipe in
            
            // Safe extraction of nutrition (API is sometimes messy here)
            var calories: Double = 0
            var protein = "0g"
            var carbs = "0g"
            var fat = "0g"
            var fiber = "0g"
            
            if let nutrition = spoonRecipe.nutrition {
                for nutrient in nutrition.nutrients {
                    switch nutrient.name.lowercased() {
                    case "calories":
                        calories = nutrient.amount
                    case "protein":
                        protein = "\(Int(nutrient.amount))g"
                    case "carbohydrates", "carbs":
                        carbs = "\(Int(nutrient.amount))g"
                    case "fat":
                        fat = "\(Int(nutrient.amount))g"
                    case "fiber":
                        fiber = "\(Int(nutrient.amount))g"
                    default:
                        break
                    }
                }
            }
            
            // Safe conversion of ingredients
            // We use '??' to provide default values if the API sends nil
            let ingredients: [Ingredient] = spoonRecipe.extendedIngredients?.map { spoonIngredient in
                Ingredient(
                    // If original name is missing, try 'name', otherwise "Unknown"
                    original: spoonIngredient.original ?? "Unknown Ingredient",
                    amount: spoonIngredient.amount ?? 0,
                    unit: spoonIngredient.unit ?? ""
                )
            } ?? []
            
            // Safe conversion of instructions
            var instructions: [InstructionWrapper] = []
            if let analyzedInstructions = spoonRecipe.analyzedInstructions {
                for instruction in analyzedInstructions {
                    if let steps = instruction.steps {
                        let convertedSteps = steps.map { step in
                            Step(number: step.number, step: step.step)
                        }
                        instructions.append(InstructionWrapper(steps: convertedSteps))
                    }
                }
            }
            
            return APIRecipe(
                id: spoonRecipe.id,
                title: spoonRecipe.title,
                image: spoonRecipe.image,
                servings: spoonRecipe.servings ?? 4,
                readyInMinutes: spoonRecipe.readyInMinutes ?? 30,
                nutrition: NutritionInfo(
                    calories: calories,
                    protein: protein,
                    carbs: carbs,
                    fat: fat,
                    fiber: fiber
                ),
                extendedIngredients: ingredients,
                analyzedInstructions: instructions,
                diets: spoonRecipe.diets ?? []
            )
        }
    }
}
