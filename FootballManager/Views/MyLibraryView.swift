
import SwiftUI

struct MyLibraryView: View {

    @State private var savedGames: [LibraryGame] = []
    @State private var searchText = ""
    @State private var selectedGenre = "All"
    @State private var selectedPlatform = "All"
    @State private var selectedYear = "All"

    // 0 = My Games, 1 = Gaming Progress
    @State private var selectedTab = 0

    private let libraryManager = LibraryManager()

    private var filteredGames: [LibraryGame] {
        savedGames.filter { libraryGame in

            let game = libraryGame.game

            let matchesSearch = searchText.isEmpty ||
                game.name.localizedCaseInsensitiveContains(searchText)

            let matchesGenre = selectedGenre == "All" ||
                (game.genres?.contains {
                    $0.name == selectedGenre
                } ?? false)

            let matchesPlatform = selectedPlatform == "All" ||
                (game.platforms?.contains {
                    $0.platform.name == selectedPlatform
                } ?? false)

            let year = game.released.map {
                String($0.prefix(4))
            } ?? ""

            let matchesYear = selectedYear == "All" ||
                year == selectedYear

            return matchesSearch &&
                matchesGenre &&
                matchesPlatform &&
                matchesYear
        }
    }

    private var availableGenres: [String] {
        Array(Set(
            savedGames.flatMap { $0.game.genres ?? [] }.map { $0.name }
        )).sorted()
    }

    private var availablePlatforms: [String] {
        Array(Set(
            savedGames.flatMap { $0.game.platforms ?? [] }
                .map { $0.platform.name }
        )).sorted()
    }

    private var availableYears: [String] {
        Array(Set(
            savedGames.compactMap {
                $0.game.released.map { String($0.prefix(4)) }
            }
        )).sorted(by: >)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                Picker("Library Section", selection: $selectedTab) {
                    Text("All Games").tag(0)
                    Text("Gaming Progress").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                if selectedTab == 0 {

                    if savedGames.isEmpty {
                        ContentUnavailableView(
                            "Your library is empty",
                            systemImage: "gamecontroller",
                            description: Text("Games you add to your library will appear here.")
                        )
                    } else {
                        List {
                            Section {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {

                                        Menu {
                                            Picker("Genre", selection: $selectedGenre) {
                                                Text("All").tag("All")

                                                ForEach(availableGenres, id: \.self) { genre in
                                                    Text(genre).tag(genre)
                                                }
                                            }
                                        } label: {
                                            Label(
                                                selectedGenre == "All" ? "Genre" : selectedGenre,
                                                systemImage: "tag"
                                            )
                                        }

                                        Menu {
                                            Picker("Platform", selection: $selectedPlatform) {
                                                Text("All").tag("All")

                                                ForEach(availablePlatforms, id: \.self) { platform in
                                                    Text(platform).tag(platform)
                                                }
                                            }
                                        } label: {
                                            Label(
                                                selectedPlatform == "All" ? "Platform" : selectedPlatform,
                                                systemImage: "gamecontroller"
                                            )
                                        }

                                        Menu {
                                            Picker("Year", selection: $selectedYear) {
                                                Text("All").tag("All")

                                                ForEach(availableYears, id: \.self) { year in
                                                    Text(year).tag(year)
                                                }
                                            }
                                        } label: {
                                            Label(
                                                selectedYear == "All" ? "Year" : selectedYear,
                                                systemImage: "calendar"
                                            )
                                        }
                                    }
                                }
                            }

                            Section {
                                if filteredGames.isEmpty {
                                    ContentUnavailableView(
                                        "No matching games",
                                        systemImage: "line.3.horizontal.decrease.circle",
                                        description: Text("Try changing your search or filters.")
                                    )
                                } else {
                                    ForEach(filteredGames) { game in
                                        NavigationLink {
                                            GameDetailView(libraryGame: game)
                                        } label: {
                                            HStack(spacing: 12) {

                                                AsyncImage(
                                                    url: URL(string: game.game.background_image ?? "")
                                                ) { image in
                                                    image
                                                        .resizable()
                                                        .scaledToFill()
                                                } placeholder: {
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .fill(Color.gray.opacity(0.2))
                                                }
                                                .frame(width: 65, height: 85)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))

                                                VStack(alignment: .leading, spacing: 5) {
                                                    Text(game.game.name)
                                                        .font(.headline)

                                                    if let released = game.game.released {
                                                        Text(released)
                                                            .font(.subheadline)
                                                            .foregroundStyle(.secondary)
                                                    }

                                                    if let rating = game.game.rating {
                                                        Text("Rating: \(rating, specifier: "%.1f")")
                                                            .font(.caption)
                                                            .foregroundStyle(.secondary)
                                                    }

                                                    Text("Status: \(game.status.rawValue)")
                                                        .font(.caption)
                                                        .foregroundStyle(.secondary)
                                                }
                                            }
                                            .padding(.vertical, 4)
                                        }
                                    }
                                }
                            }
                        }
                    }

                } else { //GAMING PROGRESS TAB
                    ScrollView {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ],
                            spacing: 16
                        ) {
                            ForEach(GameStatus.allCases, id: \.self) { status in
                                NavigationLink {
                                    StatusGamesView(
                                        status: status,
                                        games: savedGames
                                    )
                                } label: {
                                    VStack(alignment: .leading, spacing: 10) {

                                        Text(status.rawValue)
                                            .font(.headline)

                                        Text(status.description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)

                                        Text("\(savedGames.filter { $0.status == status }.count) games")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
                                    .padding()
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                .buttonStyle(.plain)
                                .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        .padding()
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search my games...")
            .navigationTitle("My Library")
            .onAppear {
                savedGames = libraryManager.getSavedGames()
            }
        }
    }
}

#Preview {
    MyLibraryView()
}
