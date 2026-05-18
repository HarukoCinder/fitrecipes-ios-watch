import SwiftUI

struct WatchIngredientView: View {
    let recipe: Recipe
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                // Title
                Text(recipe.title)
                    .font(.headline)
                    .foregroundColor(.blue)
                
                Divider()
                
                // Macros Row
                HStack {
                    MacroView(value: "\(Int(recipe.protein))", label: "Pro")
                    Spacer()
                    MacroView(value: "\(Int(recipe.carbs))", label: "Carb")
                    Spacer()
                    MacroView(value: "\(Int(recipe.fat))", label: "Fat")
                }
                .padding(.vertical, 5)
                
                Divider()
                
                // Ingredients List
                Text("Ingredients:")
                    .font(.caption)
                    .bold()
                    .foregroundColor(.secondary)
                    .padding(.top, 5)
                
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(recipe.ingredients, id: \.self) { ingredient in
                        HStack(alignment: .top) {
                            Text("•")
                                .foregroundColor(.blue)
                            Text(ingredient)
                                .font(.system(size: 14))
                        }
                    }
                }
            }
        }
        .padding()
    }
}

// Small helper view for the macros
struct MacroView: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack {
            Text(value).bold().font(.system(size: 16))
            Text(label).font(.system(size: 10)).foregroundColor(.gray)
        }
    }
}
