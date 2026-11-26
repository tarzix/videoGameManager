
import SwiftUI

struct RAWGAPITestView: View {

    @State private var searchText = ""
    @State private var games: [RAWGGame] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let apiService = RAWGAPIService()

    var body: some View {
        NavigationStack {
            VStack {

                HStack {
                    TextField("Search for a game...", text: $searchText)
                        .textFieldStyle(.roundedBorder)

                    Button("Search") {
                        Task {
                            await searchGames()
                        }
                        
                    }
                }
                .padding()

                if isLoading {
                    ProgressView("Searching...")
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .padding()
                }

                List(games) { game in

                    NavigationLink {
                        GameDetailView(libraryGame: LibraryGame(game:game, status: .backlog))
                    } label: {
                        HStack(spacing: 12) {

                            // Capa do jogo
                            AsyncImage(url: URL(string: game.background_image ?? "")) { image in
                                image
                                    .resizable()
                                    .scaledToFill()
                            } placeholder: {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.2))
                                    .overlay {
                                        Image(systemName: "gamecontroller")
                                            .foregroundStyle(.secondary)
                                    }
                            }
                            .frame(width: 110, height: 85)
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                            // Informação do jogo
                            VStack(alignment: .leading, spacing: 5) {

                                Text(game.name)
                                    .font(.headline)

                                if let released = game.released {
                                    Text(released)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                if let genres = game.genres {
                                    Text(genres.map(\.name).joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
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
                        }
                        .padding(.vertical, 5)
                    }
                }
            }
            .navigationTitle("RAWG API Test")
        }
    }
    
    
    

    private func searchGames() async {

        isLoading = true
        errorMessage = nil
        games = []

        do {
            games = try await apiService.searchGames(name: searchText)
        } catch {
            errorMessage = error.localizedDescription
            print("RAWG API Error: \(error)")
        }

        isLoading = false
    }
}
import SwiftUI




#Preview {
    RAWGAPITestView()
}


