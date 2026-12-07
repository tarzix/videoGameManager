
import SwiftUI

// MARK: - Game Detail Colors

private enum DetailColors {

    static let navy = Color(red: 0.067, green: 0.094, blue: 0.153)
    static let blue = Color(red: 0.14, green: 0.29, blue: 0.58)
    static let indigo = Color(red: 0.40, green: 0.46, blue: 0.91)
    static let purple = Color(red: 0.58, green: 0.40, blue: 0.85)
}

// MARK: - Game Detail View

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
            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Game Header

                gameHeader(displayedGame)

                // MARK: - Library Actions

                libraryActions(displayedGame)

                // MARK: - Game Information

                gameInformation(displayedGame)

                // MARK: - Genres

                if let genres = displayedGame.genres, !genres.isEmpty {
                    genresSection(genres)
                }

                // MARK: - Platforms

                if let platforms = displayedGame.platforms, !platforms.isEmpty {
                    platformsSection(platforms)
                }

                // MARK: - Description

                if let description = displayedGame.description_raw,
                   !description.isEmpty {
                    descriptionSection(description)
                }

                // MARK: - Loading and Error

                if isLoading {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Loading game details...")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }

                if let errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding()
                }

                // MARK: - RAWG Attribution

                Link(
                    "Game information provided by RAWG",
                    destination: URL(string: "https://rawg.io")!
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
            }
            .padding(.bottom, 28)
        }
        .background(Color(.systemGroupedBackground))
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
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

    // MARK: - Game Header

    private func gameHeader(_ displayedGame: RAWGGame) -> some View {

        ZStack(alignment: .bottomLeading) {

            AsyncImage(
                url: URL(string: displayedGame.background_image ?? "")
            ) { phase in

                switch phase {

                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()

                case .failure, .empty:
                    ZStack {
                        LinearGradient(
                            colors: [
                                .clear,
                                .black.opacity(0.35),
                                .black.opacity(0.85)
                            ],
                            startPoint: .center,
                            endPoint: .bottom
                        )

                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 65))
                            .foregroundStyle(.white.opacity(0.15))
                    }

                @unknown default:
                    Color(.secondarySystemGroupedBackground)
                }
            }
            .frame(height: 310)
            .frame(maxWidth: .infinity)
            .clipped()

            LinearGradient(
                colors: [
                    .clear,
                    DetailColors.navy.opacity(0.55),
                    DetailColors.navy.opacity(0.95)
                ],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 8) {

                Text("GAME DETAILS")
                    .font(.caption.weight(.bold))
                    .tracking(1.8)
                    .foregroundStyle(.white.opacity(0.75))

                Text(displayedGame.name)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(22)
        }
        .frame(height: 310)
    }

    // MARK: - Library Actions

    private func libraryActions(_ displayedGame: RAWGGame) -> some View {

        VStack(alignment: .leading, spacing: 14) {

            if !isSaved {

                Button {
                    libraryManager.addGame(displayedGame)
                    isSaved = true
                    selectedStatus = .backlog
                } label: {

                    Label(
                        "Add to My Library",
                        systemImage: "plus.circle.fill"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                }
                .buttonStyle(.borderedProminent)
                .tint(DetailColors.indigo)

            } else {

                HStack(spacing: 10) {

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)

                    Text("Added to My Library")
                        .font(.subheadline.weight(.semibold))

                    Spacer()

                    Button {
                        libraryManager.removeGame(displayedGame)
                        isSaved = false
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(.red)
                            .padding(10)
                            .background(Color.red.opacity(0.10))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove from My Library")
                }

                VStack(alignment: .leading, spacing: 10) {

                    Text("MY STATUS")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(.secondary)

                    HStack {

                        Label(
                            selectedStatus.rawValue,
                            systemImage: "bookmark.fill"
                        )
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(DetailColors.indigo)

                        Spacer()

                        Picker("Status", selection: $selectedStatus) {
                            ForEach(GameStatus.allCases, id: \.self) { status in
                                Text(status.rawValue)
                                    .tag(status)
                            }
                        }
                        .tint(DetailColors.indigo)
                        .onChange(of: selectedStatus) { _, newStatus in
                            libraryManager.updateGameStatus(
                                libraryGame,
                                to: newStatus
                            )
                        }
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18))
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Game Information

    private func gameInformation(_ displayedGame: RAWGGame) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Overview")
                .font(.title3.weight(.bold))

            HStack(spacing: 10) {

                if let released = displayedGame.released {
                    informationCard(
                        title: "RELEASE DATE",
                        value: released,
                        icon: "calendar",
                        color: DetailColors.blue
                    )
                }

                if let rating = displayedGame.rating {
                    informationCard(
                        title: "RAWG RATING",
                        value: String(format: "%.1f / 5", rating),
                        icon: "star.fill",
                        color: DetailColors.purple
                    )
                }

                if let metacritic = displayedGame.metacritic {
                    informationCard(
                        title: "METACRITIC",
                        value: "\(metacritic) / 100",
                        icon: "chart.bar.fill",
                        color: DetailColors.indigo
                    )
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func informationCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(color)

            Text(title)
                .font(.system(size: 9, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Genres

    private func genresSection(_ genres: [RAWGGenre]) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionHeading("Genres", icon: "tag.fill")

            FlowLayout(spacing: 8) {

                ForEach(genres) { genre in

                    Text(genre.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(DetailColors.indigo)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 9)
                        .background(DetailColors.indigo.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Platforms

    private func platformsSection(
        _ platforms: [RAWGPlatformEntry]
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionHeading("Available Platforms", icon: "gamecontroller.fill")

            VStack(spacing: 0) {

                ForEach(Array(platforms.enumerated()), id: \.offset) { index, entry in

                    HStack(spacing: 12) {

                        Image(systemName: "gamecontroller")
                            .font(.subheadline)
                            .foregroundStyle(DetailColors.blue)
                            .frame(width: 36, height: 36)
                            .background(DetailColors.blue.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Text(entry.platform.name)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.primary)

                        Spacer()

                        Image(systemName: "checkmark")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.green)
                    }
                    .padding(.vertical, 10)

                    if index < platforms.count - 1 {
                        Divider()
                    }
                }
            }
            .padding(.horizontal, 14)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Description

    private func descriptionSection(_ description: String) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionHeading("About this game", icon: "text.alignleft")

            Text(description)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Section Heading

    private func sectionHeading(
        _ title: String,
        icon: String
    ) -> some View {

        Label(title, systemImage: icon)
            .font(.title3.weight(.bold))
            .foregroundStyle(.primary)
    }

    // MARK: - Load Details

    private func loadGameDetails() async {

        do {
            detailedGame = try await apiService.getGameDetails(id: game.id)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

// MARK: - Flow Layout

private struct FlowLayout: Layout {

    var spacing: CGFloat = 8

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {

        let width = proposal.width ?? 0

        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {

            let size = subview.sizeThatFits(.unspecified)

            if x + size.width > width && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }

            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }

        return CGSize(
            width: width,
            height: y + rowHeight
        )
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {

        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {

            let size = subview.sizeThatFits(.unspecified)

            if x + size.width > bounds.maxX && x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }

            subview.place(
                at: CGPoint(x: x, y: y),
                proposal: ProposedViewSize(size)
            )

            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - Preview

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
