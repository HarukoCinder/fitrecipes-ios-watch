import Foundation
import WatchConnectivity
import SwiftData

class ConnectivityManager: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = ConnectivityManager()
    
    // We need access to the database to save incoming recipes
    var modelContext: ModelContext?

    override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }
    
    // Sender (iPhone calls this)
    func sendRecipe(_ recipe: APIRecipe) {
        guard WCSession.default.activationState == .activated else {
            print("Watch session not active")
            return
        }
        
        // Pack the data into a dictionary
        let recipeData: [String: Any] = [
            "id": recipe.id,
            "title": recipe.title,
            "protein": recipe.nutrition.protein, // String "25g"
            "carbs": recipe.nutrition.carbs,
            "fat": recipe.nutrition.fat,
            "ingredients": recipe.extendedIngredients.map { $0.original }
        ]
        
        // Send it
        WCSession.default.sendMessage(recipeData, replyHandler: nil) { error in
            print("Error sending recipe: \(error.localizedDescription)")
        }
    }
    
    // Receiver (Watch listens for this)
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        // This runs on a background thread, so we must switch to Main to save to SwiftData
        DispatchQueue.main.async {
            self.saveRecipeFromMessage(message)
        }
    }
    
    private func saveRecipeFromMessage(_ data: [String: Any]) {
        guard let context = modelContext else { return }
        
        // Unpack data
        guard let title = data["title"] as? String,
              let proteinStr = data["protein"] as? String,
              let carbsStr = data["carbs"] as? String,
              let fatStr = data["fat"] as? String,
              let ingredients = data["ingredients"] as? [String],
              let id = data["id"] as? Int else {
            return
        }
        
        // Clean up numbers (remove "g" and convert to Double)
        let pro = Double(proteinStr.replacingOccurrences(of: "g", with: "")) ?? 0
        let carb = Double(carbsStr.replacingOccurrences(of: "g", with: "")) ?? 0
        let fat = Double(fatStr.replacingOccurrences(of: "g", with: "")) ?? 0
        
        // Save to Watch Database
        let newRecipe = Recipe(
            recipeID: id,
            title: title,
            description: "Synced from iPhone",
            calories: 0, // We didn't send cals in this example, but you can
            protein: pro,
            carbs: carb,
            fat: fat,
            ingredients: ingredients,
            instructions: [],
            dietTypes: []
        )
        
        context.insert(newRecipe)
        print("Recipe received and saved on Watch!")
    }

    // Boilerplate Stubs 
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }
    #endif
}
