// APIConfig.swift
//
// Keep real API keys out of source control.
// The app uses mock data by default in RecipeAPIService.swift so the project can run without an API key.

struct APIConfig {
    static let apiKey = "YOUR_SPOONACULAR_API_KEY"
    static let baseURL = "https://api.spoonacular.com"
}
