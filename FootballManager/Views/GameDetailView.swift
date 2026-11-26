
import SwiftUI

struct GameDetailView: View {

    let libraryGame: LibraryGame

    private var game: RAWGGame {
        libraryGame.game
    }

    @State private var detailedGame: RAWGGame?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var isSaved = false
    @State private var selectedStatus: GameStatus = .backlog

    private let libraryManager = LibraryManager()
    private let apiService = RAWGAPIService()

    var body: some View {

        let displayedGame = detailedGame ?? game

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                AsyncImage(
                    url: URL(string: displayedGame.background_image ?? "")
                ) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                }

                Text(displayedGame.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)

                VStack(spacing: 10) {

                    if !isSaved {
                        Button {
                            libraryManager.addGame(displayedGame)
                            isSaved = true
                            selectedStatus = .backlog
                        } label: {
                            Label("Add to My Library", systemImage: "plus.circle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)

                    } else {
                        Label("Added to My Library", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)

                        Button {
                            libraryManager.removeGame(displayedGame)
                            isSaved = false
                        } label: {
                            Label("Remove from My Library", systemImage: "trash")
                                .font(.footnote)
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                    }
                }

                if isSaved {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("My Status")
                            .font(.headline)

                        Picker("Status", selection: $selectedStatus) {
                            ForEach(GameStatus.allCases, id: \.self) { status in
                                Text(status.rawValue)
                                    .tag(status)
                            }
                        }
                        .pickerStyle(.menu)
                        .onChange(of: selectedStatus) { _, newStatus in
                            libraryManager.updateGameStatus(libraryGame, to: newStatus)
                        }
                    }
                }

                if let released = displayedGame.released {
                    Label(released, systemImage: "calendar")
                }

                if let rating = displayedGame.rating {
                    Label(
                        String(format: "%.1f / 5", rating),
                        systemImage: "star.fill"
                    )
                    .foregroundStyle(.orange)
                }

                if let genres = displayedGame.genres {
                    Text("Genres")
                        .font(.headline)

                    Text(genres.map(\.name).joined(separator: ", "))
                }

                if let platforms = displayedGame.platforms {
                    Text("Platforms")
                        .font(.headline)

                    Text(
                        platforms
                            .map { $0.platform.name }
                            .joined(separator: ", ")
                    )
                }

                if let description = displayedGame.description_raw {
                    Text("Description")
                        .font(.headline)

                    Text(description)
                }

                if isLoading {
                    ProgressView("Loading details...")
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }

                Link(
                    "Data provided by RAWG",
                    destination: URL(string: "https://rawg.io")!
                )
                .font(.footnote)
            }
            .padding()
        }
        .navigationTitle("Game Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadGameDetails()
        }
        .onAppear {
            if let savedGame = libraryManager.getSavedGames().first(where: {
                $0.id == game.id
            }) {
                isSaved = true
                selectedStatus = savedGame.status
            } else {
                isSaved = false
                selectedStatus = .backlog
            }
        }
    }

    private func loadGameDetails() async {

        do {
            detailedGame = try await apiService.getGameDetails(id: game.id)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

#Preview {
    NavigationStack {
        GameDetailView(
            libraryGame: LibraryGame(
                game: RAWGGame(
                    id: 3498,
                    name: "Grand Theft Auto V",
                    background_image: nil,
                    released: nil,
                    rating: nil,
                    metacritic: nil,
                    description_raw: nil,
                    genres: nil,
                    platforms: nil
                ),
                status: .backlog
            )
        )
    }
}
