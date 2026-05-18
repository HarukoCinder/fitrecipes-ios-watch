# FitRecipes

FitRecipes is an iPhone and Apple Watch app for finding fitness-friendly recipes, saving meals locally, and checking ingredients from the watch while shopping or cooking.

I built this as a final project to practice SwiftUI, local persistence, API integration, and watchOS communication in one small app. The idea came from a simple problem: healthy recipes are everywhere online, but they are usually scattered across social media posts and blogs. FitRecipes gives the user a more structured way to search by macros, save meals, and keep ingredient lists close by.

## What it does

- Search recipes using macro and diet filters such as high-protein, low-carb, and keto.
- Pull recipe data from the Spoonacular API, with a mock-data mode for local testing.
- Save recipes locally using SwiftData.
- Add custom recipes with calories, protein, carbs, fat, ingredients, and instructions.
- View saved recipes offline.
- Send saved recipe details from the iPhone app to the Apple Watch app using WatchConnectivity.
- View recipe macros and ingredients on the watch.

## Tech stack

- Swift
- SwiftUI
- SwiftData
- WatchConnectivity
- async/await networking
- Spoonacular API
- Xcode

## Project structure

```text
FitRecipes/
├── FitRecipes/                    # iPhone app source
│   ├── Models/                     # SwiftData models and API response models
│   ├── ViewModels/                 # Recipe view model
│   ├── ContentView.swift           # Main iOS views
│   ├── ConnectivityManager.swift   # iPhone/watch sync logic
│   └── FitRecipesApp.swift
├── FitRecipesWatch Watch App/       # Apple Watch companion app
├── FitRecipes.xcodeproj
└── docs/                           # Project report
```

## Main implementation notes

The iPhone app uses SwiftData for local storage. Recipes saved by the user stay on-device, so the app can still show saved meals when there is no network connection.

The API logic is separated into `RecipeAPIService`, while the UI talks to it through `RecipeViewModel`. This kept the networking logic out of the views and made the project easier to debug.

The Apple Watch companion app uses `WCSession` through `ConnectivityManager` to receive recipe data from the phone. The watch stores its own lightweight copy of received recipes so it does not need to constantly fetch data from the phone.

## Running the project

1. Open `FitRecipes.xcodeproj` in Xcode.
2. Select the `FitRecipes` iPhone target.
3. Run the app on an iPhone simulator.
4. Optional: select the watch target and run it on a paired Apple Watch simulator.

The public version runs with mock recipe data by default. This avoids committing a real Spoonacular API key and makes the project easier to try quickly.

To use the live Spoonacular API:

1. Create a Spoonacular API key.
2. Open `FitRecipes/Models/APIConfig.swift`.
3. Replace `YOUR_SPOONACULAR_API_KEY` with your key.
4. In `FitRecipes/Models/RecipeAPIService.swift`, change `useMockData` from `true` to `false`.

## Demo login

The app seeds a few sample users on first launch.

```text
username: mateo_fit
password: 1234

username: sarah_keto
password: 1234
```

This login system is for class-project/demo purposes only. It is not production authentication.

## What I learned

The hardest parts were the Spoonacular API integration and the Apple Watch sync. The API returned some optional or missing fields, so the decoder and conversion logic had to be defensive instead of assuming every recipe had complete data. WatchConnectivity was also tricky because phone/watch communication depends on session state, simulator pairing, and background transfer behavior.

Getting those pieces working made the project feel more like a real mobile app instead of just a static SwiftUI interface.

## Future improvements

- Add secure production authentication or remove login entirely if the app stays local-only.
- Add better image caching for recipe thumbnails.
- Improve duplicate detection when saving the same recipe multiple times.
- Add nutrition goal presets for cutting, bulking, keto, and general healthy eating.
- Add grocery-list grouping so repeated ingredients are merged automatically.
