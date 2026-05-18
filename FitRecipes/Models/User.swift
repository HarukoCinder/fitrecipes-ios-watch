import Foundation
import SwiftData

// User Model
@Model
final class User {
    var userID: Int
    var username: String
    var password: String
    var firstName: String
    var lastName: String
    var email: String
    var userType: String // "bodybuilder" or "keto"
    var joinDate: Date
    
    @Relationship(deleteRule: .cascade) var recipes: [Recipe]?
    @Relationship(deleteRule: .cascade) var savedRecipes: [SavedRecipe]?
    @Relationship(deleteRule: .cascade) var comments: [Comment]?
    
    init(userID: Int, username: String, password: String, firstName: String, lastName: String, email: String, userType: String, joinDate: Date = Date()) {
        self.userID = userID
        self.username = username
        self.password = password
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.userType = userType
        self.joinDate = joinDate
    }
}

// Recipe Model
@Model
final class Recipe {
    var recipeID: Int
    var title: String
    var recipeDescription: String
    var imageURL: String?
    
    // Nutrition info
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var fiber: Double
    
    // Recipe details
    var prepTime: Int // minutes
    var cookTime: Int // minutes
    var servings: Int
    var ingredients: [String]
    var instructions: [String]
    var dietTypes: [String] // ["keto", "high-protein", etc.]
    
    var createdDate: Date
    
    @Relationship(inverse: \User.recipes) var author: User?
    @Relationship(deleteRule: .cascade) var savedBy: [SavedRecipe]?
    @Relationship(deleteRule: .cascade) var comments: [Comment]?
    
    var netCarbs: Double {
        return carbs - fiber
    }
    
    init(recipeID: Int, title: String, description: String, calories: Int,
         protein: Double, carbs: Double, fat: Double, fiber: Double = 0,
         prepTime: Int = 15, cookTime: Int = 30, servings: Int = 4,
         ingredients: [String] = [], instructions: [String] = [],
         dietTypes: [String] = [], imageURL: String? = nil) {
        self.recipeID = recipeID
        self.title = title
        self.recipeDescription = description
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.fiber = fiber
        self.prepTime = prepTime
        self.cookTime = cookTime
        self.servings = servings
        self.ingredients = ingredients
        self.instructions = instructions
        self.dietTypes = dietTypes
        self.imageURL = imageURL
        self.createdDate = Date()
    }
}

// SavedRecipe Model
@Model
final class SavedRecipe {
    var savedID: Int
    var savedDate: Date
    
    @Relationship(inverse: \User.savedRecipes) var user: User?
    @Relationship(inverse: \Recipe.savedBy) var recipe: Recipe?
    
    init(savedID: Int, savedDate: Date = Date()) {
        self.savedID = savedID
        self.savedDate = savedDate
    }
}

// Comment Model
@Model
final class Comment {
    var commentID: Int
    var text: String
    var rating: Int // 1-5 stars
    var commentDate: Date
    
    @Relationship(inverse: \User.comments) var author: User?
    @Relationship(inverse: \Recipe.comments) var recipe: Recipe?
    
    init(commentID: Int, text: String, rating: Int, commentDate: Date = Date()) {
        self.commentID = commentID
        self.text = text
        self.rating = rating
        self.commentDate = commentDate
    }
}

// Sample Data Generator
struct SampleDataGenerator {
    static func generateSampleData(context: ModelContext) {
        // Create Users - 4 Bodybuilders
        // Default password for all sample users is "1234"
        let user1 = User(userID: 1, username: "mateo_fit", password: "1234", firstName: "Mateo", lastName: "Anderson",
                        email: "mateo@email.com", userType: "bodybuilder")
        let user2 = User(userID: 2, username: "john_gains", password: "1234", firstName: "John", lastName: "Davis",
                        email: "john@email.com", userType: "bodybuilder")
        let user3 = User(userID: 3, username: "mike_muscle", password: "1234", firstName: "Mike", lastName: "Roberts",
                        email: "mike@email.com", userType: "bodybuilder")
        let user4 = User(userID: 4, username: "chris_power", password: "1234", firstName: "Chris", lastName: "Evans",
                        email: "chris@email.com", userType: "bodybuilder")
        
        // Create Users - 4 Keto Dieters
        let user5 = User(userID: 5, username: "sarah_keto", password: "1234", firstName: "Sarah", lastName: "Smith",
                        email: "sarah@email.com", userType: "keto")
        let user6 = User(userID: 6, username: "emma_lowcarb", password: "1234", firstName: "Emma", lastName: "Wilson",
                        email: "emma@email.com", userType: "keto")
        let user7 = User(userID: 7, username: "lisa_health", password: "1234", firstName: "Lisa", lastName: "Martinez",
                        email: "lisa@email.com", userType: "keto")
        let user8 = User(userID: 8, username: "anna_fit", password: "1234", firstName: "Anna", lastName: "Peterson",
                        email: "anna@email.com", userType: "keto")
        
        // Create Recipes
        let recipe1 = Recipe(
            recipeID: 1,
            title: "High-Protein Pancakes",
            description: "Fluffy protein pancakes perfect for post-workout breakfast",
            calories: 320,
            protein: 30,
            carbs: 25,
            fat: 8,
            fiber: 3,
            ingredients: [
                "1 cup oat flour",
                "2 scoops vanilla protein powder",
                "2 eggs",
                "1/2 cup almond milk",
                "1 tsp baking powder",
                "1 tbsp honey"
            ],
            instructions: [
                "Mix all dry ingredients in a bowl",
                "Whisk eggs and milk in separate bowl",
                "Combine wet and dry ingredients",
                "Cook on medium heat for 2-3 minutes each side"
            ],
            dietTypes: ["high-protein", "bodybuilding"]
        )
        recipe1.author = user1
        
        let recipe2 = Recipe(
            recipeID: 2,
            title: "Keto Avocado Bowl",
            description: "Creamy keto-friendly bowl with healthy fats",
            calories: 380,
            protein: 25,
            carbs: 8,
            fat: 28,
            fiber: 6,
            ingredients: [
                "1 large avocado",
                "4 oz grilled chicken",
                "2 tbsp olive oil",
                "1/4 cup feta cheese",
                "Mixed greens",
                "Lemon juice"
            ],
            instructions: [
                "Dice avocado and chicken",
                "Mix greens with olive oil and lemon",
                "Top with avocado, chicken, and feta",
                "Season with salt and pepper"
            ],
            dietTypes: ["keto", "low-carb"]
        )
        recipe2.author = user5
        
        let recipe3 = Recipe(
            recipeID: 3,
            title: "Chicken and Rice Power Bowl",
            description: "Classic bodybuilding meal with perfect macros",
            calories: 450,
            protein: 40,
            carbs: 45,
            fat: 10,
            fiber: 2,
            ingredients: [
                "6 oz chicken breast",
                "1 cup jasmine rice",
                "Broccoli florets",
                "1 tbsp olive oil",
                "Garlic and herbs"
            ],
            instructions: [
                "Grill seasoned chicken breast",
                "Cook rice according to package",
                "Steam broccoli until tender",
                "Combine and drizzle with olive oil"
            ],
            dietTypes: ["high-protein", "bodybuilding", "balanced"]
        )
        recipe3.author = user2
        
        // Create SavedRecipes
        let saved1 = SavedRecipe(savedID: 1)
        saved1.user = user1
        saved1.recipe = recipe2
        
        let saved2 = SavedRecipe(savedID: 2)
        saved2.user = user5
        saved2.recipe = recipe1
        
        // Create Comments
        let comment1 = Comment(commentID: 1, text: "Great recipe! Perfect macros for cutting.", rating: 5)
        comment1.author = user3
        comment1.recipe = recipe1
        
        let comment2 = Comment(commentID: 2, text: "Love this keto bowl, keeps me full for hours!", rating: 4)
        comment2.author = user6
        comment2.recipe = recipe2
        
        // Insert all data
        context.insert(user1)
        context.insert(user2)
        context.insert(user3)
        context.insert(user4)
        context.insert(user5)
        context.insert(user6)
        context.insert(user7)
        context.insert(user8)
        context.insert(recipe1)
        context.insert(recipe2)
        context.insert(recipe3)
        context.insert(saved1)
        context.insert(saved2)
        context.insert(comment1)
        context.insert(comment2)
    }
}
