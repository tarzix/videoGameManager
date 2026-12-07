
import SwiftUI

struct StatusGamesView: View {

    let status: GameStatus
    let games: [LibraryGame]

    private var filteredGames: [LibraryGame] {
        games.filter { $0.status == status }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(status.rawValue)
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Games in this category")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text("\(filteredGames.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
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
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)

                if filteredGames.isEmpty {
                    ContentUnavailableView(
                        "No Games Yet",
                        systemImage: "gamecontroller",
                        description: Text(
                            "Games with this status will appear here."
                        )
                    )
                    .padding(.top, 40)

                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredGames) { libraryGame in
                            NavigationLink {
                                GameDetailView(libraryGame: libraryGame)
                            } label: {
                                GameStatusRow(
                                    libraryGame: libraryGame
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical, 20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(status.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct GameStatusRow: View {

    let libraryGame: LibraryGame

    private var game: RAWGGame {
        libraryGame.game
    }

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

                if let rating = game.rating {
                    Label(
                        String(format: "%.1f / 5", rating),
                        systemImage: "star.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.orange)
                }

                Text(libraryGame.status.rawValue)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.blue.opacity(0.12))
                    .foregroundStyle(.blue)
                    .clipShape(Capsule())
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
    NavigationStack {
        StatusGamesView(
            status: .backlog,
            games: []
        )
    }
}
