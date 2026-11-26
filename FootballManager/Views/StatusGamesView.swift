import SwiftUI

struct StatusGamesView: View {

    let status: GameStatus
    let games: [LibraryGame]

    private var filteredGames: [LibraryGame] {
        games.filter { $0.status == status }
    }

    var body: some View {
        List {
            ForEach(filteredGames) { libraryGame in
                NavigationLink {
                    GameDetailView(libraryGame: libraryGame)
                } label: {
                    Text(libraryGame.game.name)
                }
            }
        }
        .navigationTitle(status.rawValue)
    }
}

#Preview {
    NavigationStack {
        StatusGamesView(
            status: .backlog,
            games: []
        )
    }
}
