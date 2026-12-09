import SwiftUI

struct DiscoverGamesView: View {

    @State private var searchText = ""
    @State private var games: [RAWGGame] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let apiService = RAWGAPIService()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Search bar
                    HStack(spacing: 10) {
                        TextField(
                            "Search for a game...",
                            text: $searchText
                        )
                        .submitLabel(.search)
                        .onSubmit {
                            Task {
                                await searchGames()
                            }
                        }

                        Button {
                            Task {
                                await searchGames()
                            }
                        } label: {
                            Image(systemName: "arrow.right")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 40, height: 40)
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.14, green: 0.29, blue: 0.58),
                                            Color(red: 0.40, green: 0.46, blue: 0.91)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(searchText.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
                    }
                    .padding(8)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Loading
                    if isLoading {
                        ProgressView("Searching...")
                            .padding(.top, 30)
                    }

                    // Error
                    if let errorMessage {
                        ContentUnavailableView(
                            "Something Went Wrong",
                            systemImage: "exclamationmark.triangle",
                            description: Text(errorMessage)
                        )
                    }

                    // Empty state
                    if !isLoading && errorMessage == nil && games.isEmpty {
                        ContentUnavailableView(
                            "Discover Games",
                            systemImage: "gamecontroller",
                            description: Text(
                                "Search for your favorite games and explore new ones."
                            )
                        )
                        .padding(.top, 30)
                    }

                    // Results
                    if !games.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {

                            HStack {
                                Text("Search Results")
                                    .font(.headline)

                                Spacer()

                                Text("\(games.count) games")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            LazyVStack(spacing: 12) {
                                ForEach(games) { game in
                                    NavigationLink {
                                        GameDetailView(
                                            libraryGame: LibraryGame(
                                                game: game,
                                                status: .backlog
                                            )
                                        )
                                    } label: {
                                        SearchGameRow(game: game)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Discover Games")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func searchGames() async {

        let query = searchText.trimmingCharacters(in: .whitespaces)

        guard !query.isEmpty else { return }

        isLoading = true
        errorMessage = nil
        games = []

        do {
            games = try await apiService.searchGames(name: query)
        } catch {
            errorMessage = error.localizedDescription
            print("RAWG API Error: \(error)")
        }

        isLoading = false
    }
}

// MARK: - Search Game Row

private struct SearchGameRow: View {

    let game: RAWGGame

    var body: some View {
        HStack(spacing: 14) {

            AsyncImage(
                url: URL(string: game.background_image ?? "")
            ) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                ZStack {
                    Color.gray.opacity(0.2)

                    Image(systemName: "gamecontroller")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 90, height: 115)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 7) {

                Text(game.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)

                if let released = game.released {
                    Label(
                        String(released.prefix(4)),
                        systemImage: "calendar"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                if let genres = game.genres, !genres.isEmpty {
                    Text(genres.map(\.name).joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                if let rating = game.rating {
                    Label(
                        String(format: "%.1f / 5", rating),
                        systemImage: "star.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.orange)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

#Preview {
    DiscoverGamesView()
}
