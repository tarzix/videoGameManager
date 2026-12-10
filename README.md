# Video Game Manager

Video Game Manager is a native iOS application that helps users organize their video game library, keep track of their gaming progress, explore games and discover personalized recommendations.

The application was developed using **Swift and SwiftUI**, with external services used to retrieve video game information and generate AI-powered recommendations.

## Features

### 1. Home

The home screen provides an overview of the application and quick access to its main sections.

- Displays games from the user's library.
- Provides navigation to the library, statistics and game discovery features.

### 2. My Library

Users can build and manage their personal video game collection.

- Add games to the library.
- Remove games from the library.
- View saved games and their information.
- Organize games according to their status:
  - Wishlist
  - Backlog
  - Playing
  - Completed
  - Abandoned
- Update a game's status at any time.

### 3. Game Details

Users can access detailed information about individual games.

- View the game's cover image and description.
- Check its release date and RAWG rating.
- View available genres and platforms.
- Add or remove games from the personal library.
- Change the game's library status.

### 4. Discover Games

The application allows users to search for video games using the RAWG API.

- Search games by name.
- Browse search results, including cover images and relevant information.
- Open a game's details directly from the search results.

### 5. Statistics

The statistics section provides an overview of the user's gaming library.

- Total number of games.
- Number of completed games.
- Number of games currently being played.
- Library completion rate.
- Distribution of games by status.
- Genre and platform distributions.

### 6. What Should I Play?

This feature uses an AI model to generate personalized game recommendations.

The recommendation system considers:

- The most common genres in the user's library.
- Genres associated with games in the Backlog and Wishlist.
- Games already saved in the library, which should be excluded from recommendations.

The application generates five recommendations, each containing:

- Game name.
- Genre.
- Short description.
- Explanation of why the game was recommended.

## Technologies and Services

| Technology | Purpose |
| Swift | Main programming language |
| SwiftUI | Native iOS user interface |
| RAWG Video Games Database API | Game search and metadata retrieval |
| OpenRouter API | Access to an AI model for game recommendations |
| URLSession | HTTP requests to external APIs |
| JSONDecoder | JSON response decoding |

The application follows a native iOS development approach. No cross-platform framework was used.

## Requirements

To build and run the application, the following are required:

- A Mac running macOS.
- Xcode.
- An iOS Simulator or a compatible iPhone.
- An internet connection.
- A RAWG API key.
- An OpenRouter API key.

## Setup and Installation

### 1. Clone the repository

Open Terminal and run:

```
git clone https://github.com/tarzix/videoGameManager.git
```

Navigate to the project directory:

```
cd videoGameManager
```

### 2. Configure API keys

The API configuration file is excluded from the repository to prevent API credentials from being exposed publicly.

Before running the application, create an `APIConfig.swift` file in the project, using the same location and target membership as the other project source files.

The file must define the following configuration values:

- `baseURL`
- `apiKey`
- 
- `openRouterBaseURL`
- `openRouterAPIKey`
- `openRouterModel`

Use the following base URLs and model:

```
static let BaseURL = "https://api.rawg.io/api"
static let openRouterBaseURL = "https://openrouter.ai/api/v1"
static let openRouterModel = "openrouter/free"
```

Obtain the required API keys from:

- RAWG: https://rawg.io/apidocs
- OpenRouter: https://openrouter.ai/settings/keys

Insert your own API keys in the corresponding properties.

**Important:** Do not commit or publish `APIConfig.swift` or expose your API keys publicly.

### 3. Open the project

Open the `.xcodeproj` file in Xcode.

Select the application target and choose an available iOS Simulator.

### 4. Build and run

In Xcode:

1. Select the desired iOS Simulator.
2. Build the application using **Product → Build** or `⌘ + B`.
3. Run the application using **Product → Run** or `⌘ + R`.

The application will launch in the selected simulator.

An internet connection is required for features that retrieve information from RAWG or generate AI recommendations.

## Project Structure

The project is organized into Swift files responsible for the application's views, data models and API communication.

Main components include:

- `ContentView.swift` – Main application navigation.
- `HomeContentView.swift` – Home screen.
- `MyLibraryView.swift` – Personal game library.
- `GameDetailView.swift` – Individual game information and library management.
- `StatisticsView.swift` – Library statistics.
- `StatusGamesView.swift` – Games filtered by status.
- `DiscoverGamesView.swift` – Game search interface.
- `WhatShouldIPlayView.swift` – AI-powered recommendations.
- `RAWGAPIService.swift` – Communication with the RAWG API and game data models.
- `LibraryManager.swift` – Library management and recommendation context.
- `GameRecommendation.swift` – Recommendation data model.
- `OpenRouterAPIService.swift` – AI recommendation service implementation using OpenRouter.

## Notes

- The application retrieves game information from the RAWG Video Games Database.
- AI-generated recommendations depend on the availability of the OpenRouter service and the selected model.
- API credentials must be configured locally before running the application.
- The application is intended as an academic project and prototype.
