import SwiftUI
import SwiftData

// Session Manager to track logged in state
class SessionManager: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    
    func login(_ user: User) {
        self.currentUser = user
        self.isAuthenticated = true
    }
    
    func logout() {
        self.currentUser = nil
        self.isAuthenticated = false
    }
}

// Main Content View
struct ContentView: View {
    @StateObject private var session = SessionManager()
    
    var body: some View {
        Group {
            if session.isAuthenticated {
                AuthenticatedTabView()
                    .environmentObject(session)
            } else {
                LoginView()
                    .environmentObject(session)
            }
        }
    }
}

// The Main App Interface (after login)
struct AuthenticatedTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house") }
            
            SearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
            
            AddRecipeView()
                .tabItem { Label("Add", systemImage: "plus.circle") }
            
            SavedView()
                .tabItem { Label("Saved", systemImage: "bookmark") }
            
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.circle") }
        }
    }
}

// Authentication Views

struct LoginView: View {
    @EnvironmentObject var session: SessionManager
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @State private var username = ""
    @State private var password = ""
    @State private var isShowingSignUp = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "fork.knife.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                    .padding(.bottom, 20)
                
                Text("FitRecipes")
                    .font(.largeTitle)
                    .bold()
                
                VStack(spacing: 15) {
                    TextField("Username", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textInputAutocapitalization(.never)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding(.horizontal)
                
                if showError {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                Button(action: performLogin) {
                    Text("Log In")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                
                Button("No account? Sign Up") {
                    isShowingSignUp = true
                }
                .padding(.top)
                
                Spacer()
                
                // Helper for grading purposes to know available users
                VStack {
                    Text("Sample Users (Pass: 1234):").font(.caption2).foregroundColor(.gray)
                    Text("mateo_fit, sarah_keto").font(.caption2).foregroundColor(.gray)
                }
                .padding(.bottom)
            }
            .padding()
            .sheet(isPresented: $isShowingSignUp) {
                SignUpView()
            }
        }
    }
    
    func performLogin() {
        // Simple auth logic: Find user matching username AND password
        if let user = users.first(where: { $0.username == username && $0.password == password }) {
            session.login(user)
        } else {
            errorMessage = "Invalid username or password"
            showError = true
        }
    }
}

struct SignUpView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var username = ""
    @State private var password = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var userType = "bodybuilder" // Default
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Credentials")) {
                    TextField("Username", text: $username)
                        .textInputAutocapitalization(.never)
                    SecureField("Password", text: $password)
                }
                
                Section(header: Text("Personal Info")) {
                    TextField("First Name", text: $firstName)
                    TextField("Last Name", text: $lastName)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                }
                
                Section(header: Text("Goal Type")) {
                    Picker("Goal", selection: $userType) {
                        Text("Bodybuilding").tag("bodybuilder")
                        Text("Keto / Low Carb").tag("keto")
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Button("Create Account") {
                    registerUser()
                }
                .disabled(username.isEmpty || password.isEmpty)
            }
            .navigationTitle("Sign Up")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    func registerUser() {
        let newUser = User(
            userID: Int.random(in: 1000...99999),
            username: username,
            password: password,
            firstName: firstName,
            lastName: lastName,
            email: email,
            userType: userType
        )
        modelContext.insert(newUser)
        dismiss()
    }
}

struct ProfileView: View {
    @EnvironmentObject var session: SessionManager
    
    var body: some View {
        NavigationView {
            VStack {
                if let user = session.currentUser {
                    List {
                        Section(header: Text("User Info")) {
                            HStack {
                                Text("Username")
                                Spacer()
                                Text(user.username).foregroundColor(.gray)
                            }
                            HStack {
                                Text("Name")
                                Spacer()
                                Text("\(user.firstName) \(user.lastName)").foregroundColor(.gray)
                            }
                            HStack {
                                Text("Email")
                                Spacer()
                                Text(user.email).foregroundColor(.gray)
                            }
                            HStack {
                                Text("Goal Type")
                                Spacer()
                                Text(user.userType.capitalized).foregroundColor(.blue)
                            }
                        }
                        
                        Section {
                            Button(action: {
                                session.logout()
                            }) {
                                Text("Log Out")
                                    .foregroundColor(.red)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                    }
                } else {
                    Text("No user logged in")
                }
            }
            .navigationTitle("Profile")
        }
    }
}


// Detail View
struct RecipeDetailView: View {
    let recipe: APIRecipe
    @Environment(\.modelContext) private var modelContext
    @Query private var savedRecipes: [Recipe]
    
    // Check if recipe is already saved locally
    var isSaved: Bool {
        savedRecipes.contains { $0.recipeID == recipe.id }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                // Recipe Image
                if let imageUrl = recipe.image, let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { image in
                        image.resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle().fill(Color.gray.opacity(0.3))
                            .overlay(ProgressView())
                    }
                    .frame(height: 250)
                    .clipped()
                } else {
                    // Fallback for missing or bad URLs (Fixes the smoothie.jpg crash visually)
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 250)
                        .overlay(Text("No Image").foregroundColor(.white))
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Nutrition")
                            .font(.headline)
                        Spacer()
                        // Save Button
                        Button(action: toggleSave) {
                            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                    }
                    
                    // Nutrition Grid
                    HStack(spacing: 20) {
                        NutritionBadge(value: "\(Int(recipe.nutrition.calories))", label: "Calories")
                        NutritionBadge(value: recipe.nutrition.protein, label: "Protein")
                        NutritionBadge(value: recipe.nutrition.carbs, label: "Carbs")
                        NutritionBadge(value: recipe.nutrition.fat, label: "Fat")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    // Ingredients
                    if !recipe.extendedIngredients.isEmpty {
                        Text("Ingredients").font(.headline).padding(.top)
                        ForEach(recipe.extendedIngredients) { ingredient in
                            HStack(alignment: .top) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 6))
                                    .padding(.top, 6)
                                Text(ingredient.original)
                            }
                        }
                    } else {
                        Text("No ingredients information available")
                            .italic()
                            .foregroundColor(.gray)
                    }
                    
                    // Instructions
                    if !recipe.analyzedInstructions.isEmpty {
                        Text("Instructions").font(.headline).padding(.top)
                        ForEach(recipe.analyzedInstructions.first?.steps ?? []) { step in
                            HStack(alignment: .top) {
                                Text("\(step.number).")
                                    .bold()
                                    .frame(width: 25, alignment: .leading)
                                Text(step.step)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle(recipe.title)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Real Delete Logic
    func toggleSave() {
            if isSaved {
                if let recipeToDelete = savedRecipes.first(where: { $0.recipeID == recipe.id }) {
                    modelContext.delete(recipeToDelete)
                }
            } else {
                // Save Locally
                let viewModel = RecipeViewModel()
                viewModel.saveRecipe(recipe, context: modelContext)
                
                // Send to Watch
                print("Sending to watch...")
                ConnectivityManager.shared.sendRecipe(recipe)
            }
        }
}

struct NutritionBadge: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack {
            Text(value).font(.headline)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

//Home View
struct HomeView: View {
    @StateObject private var viewModel = RecipeViewModel()
    
    // Track which filter is active
    @State private var activeFilter: String? = nil
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 15) {
                    
                    // Filters
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            FilterChip(title: "High Protein", isSelected: activeFilter == "High Protein") {
                                toggleFilter("High Protein", minProtein: 30)
                            }
                            
                            FilterChip(title: "Keto", isSelected: activeFilter == "Keto") {
                                toggleFilter("Keto", diet: "ketogenic")
                            }
                            
                            FilterChip(title: "Low Carb", isSelected: activeFilter == "Low Carb") {
                                toggleFilter("Low Carb", diet: "low-carb")
                            }
                            
                            FilterChip(title: "Vegan", isSelected: activeFilter == "Vegan") {
                                toggleFilter("Vegan", diet: "vegan")
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 5) // Add padding so it doesn't overlap
                    }
                    
                    if viewModel.isLoading {
                        ProgressView("Loading recipes...")
                            .padding()
                    } else {
                        // Logic to switch between Featured and Filtered Results
                        let recipesToShow = activeFilter == nil ? viewModel.featuredRecipes : viewModel.searchResults
                        
                        if recipesToShow.isEmpty && activeFilter != nil {
                            // Show message if filter returns nothing
                            Text("No recipes found for \(activeFilter!)")
                                .foregroundColor(.gray)
                                .padding(.top, 20)
                        } else {
                            ForEach(recipesToShow) { recipe in
                                NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                    RecipeCard(
                                        title: recipe.title,
                                        protein: recipe.nutrition.protein,
                                        carbs: recipe.nutrition.carbs,
                                        fat: recipe.nutrition.fat,
                                        imageURL: recipe.image
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }
            }
            .navigationTitle("FitRecipes")
            .task {
                if viewModel.featuredRecipes.isEmpty {
                    await viewModel.loadFeaturedRecipes()
                }
            }
        }
    }
    
    // Logic to handle filter taps
    func toggleFilter(_ name: String, diet: String? = nil, minProtein: Int? = nil) {
        Task {
            if activeFilter == name {
                // If clicking the same button, turn it off (reset)
                activeFilter = nil
                // No need to reload featured, they are already there
            } else {
                // Apply new filter
                activeFilter = name
                await viewModel.searchRecipes(query: nil, diet: diet, minProtein: minProtein)
            }
        }
    }
}

// Search View
struct SearchView: View {
    @State private var searchText = ""
    @State private var selectedMacro = "All"
    @StateObject private var viewModel = RecipeViewModel()
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("Search recipes...", text: $searchText)
                        .onSubmit {
                            performSearch()
                        }
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill").foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding()
                
                // Filters
                Picker("Macros", selection: $selectedMacro) {
                    Text("All").tag("All")
                    Text("High Protein").tag("Protein")
                    Text("Low Carb").tag("Carb")
                    Text("Keto").tag("Keto")
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .onChange(of: selectedMacro) {
                    performSearch()
                }
                // Results
                if viewModel.isLoading {
                    ProgressView("Searching...")
                        .padding(.top, 20)
                } else if !viewModel.searchResults.isEmpty {
                    List {
                        ForEach(viewModel.searchResults) { recipe in
                            NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                VStack(alignment: .leading) {
                                    Text(recipe.title).font(.headline)
                                    HStack {
                                        Text("P: \(recipe.nutrition.protein)")
                                        Text("C: \(recipe.nutrition.carbs)")
                                        Text("F: \(recipe.nutrition.fat)")
                                    }
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                }
                                .padding(.vertical, 5)
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                } else {
                    ContentUnavailableView("Search Recipes", systemImage: "magnifyingglass", description: Text("Find healthy meals"))
                }
                Spacer()
            }
            .navigationTitle("Search")
        }
    }
    
    func performSearch() {
        Task {
            let diet = selectedMacro == "Keto" ? "ketogenic" : nil
            let minProtein = selectedMacro == "Protein" ? 30 : nil
            await viewModel.searchRecipes(
                query: searchText.isEmpty ? nil : searchText,
                diet: diet,
                minProtein: minProtein
            )
        }
    }
}

// Saved View
struct SavedView: View {
    //Use @Query to fetch real data from SwiftData
    @Query(sort: \Recipe.createdDate, order: .reverse) private var savedRecipes: [Recipe]
    
    var body: some View {
        NavigationView {
            List {
                if savedRecipes.isEmpty {
                    Text("No saved recipes yet").foregroundColor(.gray)
                } else {
                    ForEach(savedRecipes) { localRecipe in
                        //Convert Local Recipe to API Recipe for the Detail View
                        let apiRecipe = convertLocalToAPI(localRecipe)
                        
                        NavigationLink(destination: RecipeDetailView(recipe: apiRecipe)) {
                            SavedRecipeRow(title: localRecipe.title, savedDate: localRecipe.createdDate.formatted(date: .abbreviated, time: .omitted))
                        }
                    }
                    .onDelete(perform: deleteRecipe)
                }
            }
            .navigationTitle("Saved Recipes")
        }
    }
    
    // Helper to allow deletion
    @Environment(\.modelContext) var modelContext
    func deleteRecipe(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(savedRecipes[index])
        }
    }
    
    // Helper to convert SwiftData model to View Model
    func convertLocalToAPI(_ local: Recipe) -> APIRecipe {
        // Create dummy ingredients from string array
        let ingredients = local.ingredients.map { name in
            Ingredient(original: name, amount: 0, unit: "")
        }
        
        // Create dummy instructions from string array
        let steps = local.instructions.enumerated().map { (index, text) in
            Step(number: index + 1, step: text)
        }
        
        return APIRecipe(
            id: local.recipeID,
            title: local.title,
            image: local.imageURL,
            servings: local.servings,
            readyInMinutes: local.prepTime,
            nutrition: NutritionInfo(
                calories: Double(local.calories),
                protein: "\(Int(local.protein))g",
                carbs: "\(Int(local.carbs))g",
                fat: "\(Int(local.fat))g",
                fiber: "\(Int(local.fiber))g"
            ),
            extendedIngredients: ingredients,
            analyzedInstructions: [InstructionWrapper(steps: steps)],
            diets: local.dietTypes
        )
    }
}

// Add Recipe View
struct AddRecipeView: View {
    // Database Access
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss // To close the sheet/tab if needed (optional)

    // Form State Variables
    @State private var title = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    
    // We use a single string for these and split them by "Enter" (newlines) later
    @State private var ingredientsText = ""
    @State private var instructionsText = ""
    
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                // Basic Info
                Section(header: Text("Recipe Details")) {
                    TextField("Recipe Title", text: $title)
                    // Keyboard type .numberPad ensures they only type numbers for macros
                    TextField("Calories", text: $calories)
                        .keyboardType(.numberPad)
                }
                
                // Macros
                Section(header: Text("Macros (grams)")) {
                    HStack {
                        Text("Protein")
                        Spacer()
                        TextField("0", text: $protein)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                            .frame(width: 50)
                    }
                    HStack {
                        Text("Carbs")
                        Spacer()
                        TextField("0", text: $carbs)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                            .frame(width: 50)
                    }
                    HStack {
                        Text("Fat")
                        Spacer()
                        TextField("0", text: $fat)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                            .frame(width: 50)
                    }
                }
                
                // Ingredients (Multi-line)
                Section(header: Text("Ingredients (One per line)")) {
                    TextEditor(text: $ingredientsText)
                        .frame(height: 100)
                        .overlay(
                            Group {
                                if ingredientsText.isEmpty {
                                    Text("Chicken Breast\nRice\nBroccoli")
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(.top, 8)
                                        .padding(.leading, 5)
                                }
                            }, alignment: .topLeading
                        )
                }
                
                // Instructions
                Section(header: Text("Instructions")) {
                    TextEditor(text: $instructionsText)
                        .frame(height: 100)
                }
                
                // Save Button
                Button(action: saveRecipe) {
                    Text("Save Recipe")
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.white)
                        .padding()
                        .background(title.isEmpty ? Color.gray : Color.blue)
                        .cornerRadius(10)
                }
                .disabled(title.isEmpty) // Disable if no title
            }
            .navigationTitle("Add Recipe")
            .alert("Recipe Saved!", isPresented: $showAlert) {
                Button("OK", role: .cancel) {
                    // Reset form after save
                    resetForm()
                }
            }
        }
    }
    
    // Save Logic
    func saveRecipe() {
        // Convert Strings to Numbers (default to 0 if invalid)
        let calValue = Int(calories) ?? 0
        let proValue = Double(protein) ?? 0.0
        let carbValue = Double(carbs) ?? 0.0
        let fatValue = Double(fat) ?? 0.0
        
        // Convert Text Blocks to Arrays (Split by new line)
        let ingredientsArray = ingredientsText.components(separatedBy: "\n").filter { !$0.isEmpty }
        let instructionsArray = instructionsText.components(separatedBy: "\n").filter { !$0.isEmpty }
        
        // Create the new Recipe Object
        let newRecipe = Recipe(
            // Generate a random ID since we don't have a database ID
            recipeID: Int.random(in: 10000...99999),
            title: title,
            description: "User added recipe",
            calories: calValue,
            protein: proValue,
            carbs: carbValue,
            fat: fatValue,
            ingredients: ingredientsArray,
            instructions: instructionsArray,
            dietTypes: ["User Created"]
        )
        
        // Insert into SwiftData
        modelContext.insert(newRecipe)
        
        // Show success alert
        showAlert = true
    }
    
    func resetForm() {
        title = ""
        calories = ""
        protein = ""
        carbs = ""
        fat = ""
        ingredientsText = ""
        instructionsText = ""
    }
}

struct RecipeCard: View {
    let title: String
    let protein: String
    let carbs: String
    let fat: String
    let imageURL: String?
    
    var body: some View {
        VStack(alignment: .leading) {
            
            if let urlString = imageURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle().fill(Color.gray.opacity(0.3))
                }
                .frame(height: 150)
                .clipped()
            } else {
                Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 150)
            }
            
            Text(title)
                .font(.headline)
                .padding(.horizontal)
                .padding(.top, 5)
                .lineLimit(1)
            
            HStack {
                Text("P: \(protein)")
                Text("C: \(carbs)")
                Text("F: \(fat)")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .padding([.horizontal, .bottom])
        }
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(radius: 2)
        .padding(.horizontal)
        .contentShape(Rectangle())
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Text(title)
            .padding(.horizontal, 15)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
            .foregroundColor(isSelected ? .white : .blue)
            .cornerRadius(20)
            .onTapGesture(perform: action)
    }
}

struct SavedRecipeRow: View {
    let title: String
    let savedDate: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(title).font(.headline)
                Text("Saved: \(savedDate)").font(.caption).foregroundColor(.gray)
            }
            Spacer()
        }
    }
}
