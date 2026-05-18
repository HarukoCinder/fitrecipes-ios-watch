
import Foundation

//Mock API Response Models
struct APIRecipe: Codable, Identifiable {
    let id: Int
    let title: String
    let image: String?
    let servings: Int
    let readyInMinutes: Int
    let nutrition: NutritionInfo
    let extendedIngredients: [Ingredient]
    let analyzedInstructions: [InstructionWrapper]
    let diets: [String]
}

struct SpoonacularResponse: Codable {
    let results: [SpoonacularRecipe]
}

struct SpoonacularRecipe: Codable {
    let id: Int
    let title: String
    let image: String?
    let nutrition: SpoonacularNutrition?
    let servings: Int?
    let readyInMinutes: Int?
    let extendedIngredients: [SpoonacularIngredient]?
    let analyzedInstructions: [SpoonacularInstruction]?
    let diets: [String]?
}

struct SpoonacularNutrition: Codable {
    let nutrients: [SpoonacularNutrient]
}

struct SpoonacularNutrient: Codable {
    let name: String
    let amount: Double
    let unit: String
}

struct SpoonacularIngredient: Codable {
    let id: Int?
    let original: String?
    let amount: Double?
    let unit: String?
}

struct SpoonacularInstruction: Codable {
    let steps: [SpoonacularStep]?
}

struct SpoonacularStep: Codable {
    let number: Int
    let step: String
}

struct NutritionInfo: Codable {
    let calories: Double
    let protein: String
    let carbs: String
    let fat: String
    let fiber: String
}

// Identifiable and UUID
struct Ingredient: Codable, Identifiable {
    var id: UUID = UUID()
    let original: String
    let amount: Double
    let unit: String
    
    enum CodingKeys: String, CodingKey {
        case original, amount, unit
    }
}

struct InstructionWrapper: Codable {
    let steps: [Step]
}

struct Step: Codable, Identifiable {
    var id: Int { number }
    let number: Int
    let step: String
}

// Mock API Service
class MockRecipeAPI {
    static let shared = MockRecipeAPI()
    
    // Simulated network delay
    private func simulateNetworkDelay() async throws {
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
    }
    
    // Search recipes with filters
    func searchRecipes(query: String? = nil, diet: String? = nil, minProtein: Int? = nil) async throws -> [APIRecipe] {
        try await simulateNetworkDelay()
        
        // Return mock data based on filters
        var recipes = getMockRecipes()
        
        if let query = query?.lowercased() {
            recipes = recipes.filter { $0.title.lowercased().contains(query) }
        }
        
        if let diet = diet {
            recipes = recipes.filter { $0.diets.contains(diet) }
        }
        
        if let minProtein = minProtein {
            recipes = recipes.filter { 
                let proteinValue = Double($0.nutrition.protein.replacingOccurrences(of: "g", with: "")) ?? 0
                return proteinValue >= Double(minProtein)
            }
        }
        
        return recipes
    }
    
    // Get recipe by ID
    func getRecipeDetail(id: Int) async throws -> APIRecipe? {
        try await simulateNetworkDelay()
        return getMockRecipes().first { $0.id == id }
    }
    
    // Get random recipes
    func getRandomRecipes(count: Int = 5) async throws -> [APIRecipe] {
        try await simulateNetworkDelay()
        let recipes = getMockRecipes()
        return Array(recipes.shuffled().prefix(count))
    }
    
    // Mock recipe data
    private func getMockRecipes() -> [APIRecipe] {
        return [
            APIRecipe(
                id: 101,
                title: "Protein Power Smoothie",
                image: "smoothie.jpg",
                servings: 1,
                readyInMinutes: 5,
                nutrition: NutritionInfo(calories: 280, protein: "35g", carbs: "20g", fat: "8g", fiber: "4g"),
                extendedIngredients: [
                    Ingredient(original: "1 scoop whey protein", amount: 30, unit: "g"),
                    Ingredient(original: "1 banana", amount: 1, unit: ""),
                    Ingredient(original: "1 cup almond milk", amount: 240, unit: "ml"),
                    Ingredient(original: "1 tbsp peanut butter", amount: 15, unit: "g")
                ],
                analyzedInstructions: [
                    InstructionWrapper(steps: [
                        Step(number: 1, step: "Add all ingredients to blender"),
                        Step(number: 2, step: "Blend until smooth"),
                        Step(number: 3, step: "Pour and enjoy")
                    ])
                ],
                diets: ["high-protein", "gluten-free"]
            ),
            
            APIRecipe(
                id: 102,
                title: "Keto Cauliflower Mac and Cheese",
                image: "keto-mac.jpg",
                servings: 4,
                readyInMinutes: 30,
                nutrition: NutritionInfo(calories: 220, protein: "15g", carbs: "6g", fat: "18g", fiber: "2g"),
                extendedIngredients: [
                    Ingredient(original: "1 head cauliflower", amount: 500, unit: "g"),
                    Ingredient(original: "1 cup cheddar cheese", amount: 100, unit: "g"),
                    Ingredient(original: "1/2 cup heavy cream", amount: 120, unit: "ml"),
                    Ingredient(original: "2 tbsp butter", amount: 30, unit: "g")
                ],
                analyzedInstructions: [
                    InstructionWrapper(steps: [
                        Step(number: 1, step: "Cut cauliflower into florets"),
                        Step(number: 2, step: "Boil until tender"),
                        Step(number: 3, step: "Make cheese sauce with cream and cheese"),
                        Step(number: 4, step: "Mix and bake for 15 minutes")
                    ])
                ],
                diets: ["keto", "low-carb", "gluten-free"]
            ),
            
            APIRecipe(
                id: 103,
                title: "Grilled Chicken Meal Prep",
                image: "chicken-prep.jpg",
                servings: 4,
                readyInMinutes: 45,
                nutrition: NutritionInfo(calories: 380, protein: "42g", carbs: "35g", fat: "9g", fiber: "5g"),
                extendedIngredients: [
                    Ingredient(original: "4 chicken breasts", amount: 600, unit: "g"),
                    Ingredient(original: "2 cups brown rice", amount: 400, unit: "g"),
                    Ingredient(original: "Broccoli", amount: 300, unit: "g"),
                    Ingredient(original: "Olive oil", amount: 30, unit: "ml")
                ],
                analyzedInstructions: [
                    InstructionWrapper(steps: [
                        Step(number: 1, step: "Season and grill chicken"),
                        Step(number: 2, step: "Cook brown rice"),
                        Step(number: 3, step: "Steam broccoli"),
                        Step(number: 4, step: "Divide into meal prep containers")
                    ])
                ],
                diets: ["high-protein", "balanced", "dairy-free"]
            ),
            
            APIRecipe(
                id: 104,
                title: "Keto Bacon Egg Cups",
                image: "egg-cups.jpg",
                servings: 6,
                readyInMinutes: 25,
                nutrition: NutritionInfo(calories: 180, protein: "14g", carbs: "2g", fat: "14g", fiber: "0g"),
                extendedIngredients: [
                    Ingredient(original: "12 eggs", amount: 600, unit: "g"),
                    Ingredient(original: "6 bacon strips", amount: 150, unit: "g"),
                    Ingredient(original: "1/2 cup cheese", amount: 50, unit: "g")
                ],
                analyzedInstructions: [
                    InstructionWrapper(steps: [
                        Step(number: 1, step: "Line muffin tin with bacon"),
                        Step(number: 2, step: "Beat eggs and pour into cups"),
                        Step(number: 3, step: "Top with cheese"),
                        Step(number: 4, step: "Bake at 350F for 20 minutes")
                    ])
                ],
                diets: ["keto", "low-carb", "gluten-free"]
            ),
            
            APIRecipe(
                id: 105,
                title: "Post-Workout Protein Pasta",
                image: "protein-pasta.jpg",
                servings: 2,
                readyInMinutes: 20,
                nutrition: NutritionInfo(calories: 420, protein: "38g", carbs: "48g", fat: "12g", fiber: "8g"),
                extendedIngredients: [
                    Ingredient(original: "Protein pasta", amount: 200, unit: "g"),
                    Ingredient(original: "Ground turkey", amount: 250, unit: "g"),
                    Ingredient(original: "Marinara sauce", amount: 200, unit: "ml"),
                    Ingredient(original: "Parmesan cheese", amount: 30, unit: "g")
                ],
                analyzedInstructions: [
                    InstructionWrapper(steps: [
                        Step(number: 1, step: "Cook protein pasta according to package"),
                        Step(number: 2, step: "Brown ground turkey"),
                        Step(number: 3, step: "Add marinara sauce"),
                        Step(number: 4, step: "Serve with parmesan")
                    ])
                ],
                diets: ["high-protein", "bodybuilding"]
            )
        ]
    }
}


