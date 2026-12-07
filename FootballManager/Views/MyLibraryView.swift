
import SwiftUI

// MARK: - Library Colors

private enum LibraryColors {

    static let navy = Color(red: 0.067, green: 0.094, blue: 0.153)
    static let blue = Color(red: 0.14, green: 0.29, blue: 0.58)
    static let indigo = Color(red: 0.40, green: 0.46, blue: 0.91)
    static let purple = Color(red: 0.58, green: 0.40, blue: 0.85)
}

// MARK: - My Library View

struct MyLibraryView: View {

    @State private var savedGames: [LibraryGame] = []
    @State private var searchText = ""
    @State private var selectedGenre = "All"
    @State private var selectedPlatform = "All"
    @State private var selectedYear = "All"

    // 0 = All Games, 1 = Gaming Progress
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

    private var hasActiveFilters: Bool {
        selectedGenre != "All" ||
        selectedPlatform != "All" ||
        selectedYear != "All"
    }

    var body: some View {

        NavigationStack {

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {

                    // MARK: - Collection Overview

                    HStack(spacing: 16) {

                        Image(systemName: "books.vertical.fill")
                            .font(.system(size: 27, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(.white.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 17))

                        VStack(alignment: .leading, spacing: 5) {

                            Text("Your collection")
                                .font(.headline)
                                .foregroundStyle(.white)

                            Text("\(savedGames.count) games in your library")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.75))
                        }

                        Spacer()
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        LinearGradient(
                            colors: [
                                LibraryColors.navy,
                                LibraryColors.blue,
                                LibraryColors.indigo.opacity(0.9)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    // MARK: - Library Tabs

                    Picker("Library Section", selection: $selectedTab) {
                        Text("All Games").tag(0)
                        Text("Gaming Progress").tag(1)
                    }
                    .pickerStyle(.segmented)

                    // MARK: - Selected Content

                    if selectedTab == 0 {
                        allGamesContent
                    } else {
                        gamingProgressContent
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 28)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("My Library")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $searchText,
                prompt: "Search my games..."
            )
            .onAppear {
                savedGames = libraryManager.getSavedGames()
            }
        }
    }

    // MARK: - All Games Content

    private var allGamesContent: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack {
                Text("My Games")
                    .font(.title3.weight(.bold))

                Spacer()

                Text("\(filteredGames.count) games")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // Filters

            ScrollView(.horizontal, showsIndicators: false) {

                HStack(spacing: 8) {

                    filterMenu(
                        title: "Genre",
                        selection: $selectedGenre,
                        options: availableGenres,
                        icon: "tag.fill"
                    )

                    filterMenu(
                        title: "Platform",
                        selection: $selectedPlatform,
                        options: availablePlatforms,
                        icon: "gamecontroller.fill"
                    )

                    filterMenu(
                        title: "Year",
                        selection: $selectedYear,
                        options: availableYears,
                        icon: "calendar"
                    )

                    if hasActiveFilters {
                        Button {
                            selectedGenre = "All"
                            selectedPlatform = "All"
                            selectedYear = "All"
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                                .padding(10)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear filters")
                    }
                }
            }

            // Game List

            if savedGames.isEmpty {

                ContentUnavailableView(
                    "Your library is empty",
                    systemImage: "gamecontroller",
                    description: Text("Games you add to your library will appear here.")
                )
                .padding(.top, 24)

            } else if filteredGames.isEmpty {

                ContentUnavailableView(
                    "No matching games",
                    systemImage: "line.3.horizontal.decrease.circle",
                    description: Text("Try changing your search or filters.")
                )
                .padding(.top, 24)

            } else {

                LazyVStack(spacing: 12) {

                    ForEach(filteredGames) { game in

                        NavigationLink {
                            GameDetailView(libraryGame: game)
                        } label: {
                            LibraryGameCard(libraryGame: game)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Filter Menu

    private func filterMenu(
        title: String,
        selection: Binding<String>,
        options: [String],
        icon: String
    ) -> some View {

        Menu {

            Picker(title, selection: selection) {

                Text("All").tag("All")

                ForEach(options, id: \.self) { option in
                    Text(option).tag(option)
                }
            }

        } label: {

            HStack(spacing: 6) {

                Image(systemName: icon)

                Text(selection.wrappedValue == "All"
                     ? title
                     : selection.wrappedValue)

                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(
                selection.wrappedValue == "All"
                ? Color.primary
                : LibraryColors.indigo
            )
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(
                        selection.wrappedValue == "All"
                        ? Color(.separator).opacity(0.15)
                        : LibraryColors.indigo.opacity(0.35),
                        lineWidth: 1
                    )
            }
        }
    }

    // MARK: - Gaming Progress Content

  
    private var gamingProgressContent: some View {

        VStack(alignment: .leading, spacing: 16) {

            VStack(alignment: .leading, spacing: 5) {

                Text("Your gaming progress")
                    .font(.title3.weight(.bold))

                Text("Explore your games by their current status.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {

                ForEach(GameStatus.allCases, id: \.self) { status in

                    NavigationLink {
                        StatusGamesView(
                            status: status,
                            games: savedGames
                        )
                    } label: {

                        StatusCard(
                            status: status,
                            gameCount: savedGames.filter {
                                $0.status == status
                            }.count
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Library Game Card

private struct LibraryGameCard: View {

    let libraryGame: LibraryGame

    var body: some View {

        HStack(spacing: 14) {

            AsyncImage(
                url: URL(string: libraryGame.game.background_image ?? "")
            ) { phase in

                switch phase {

                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()

                case .failure, .empty:
                    ZStack {
                        Color(.tertiarySystemGroupedBackground)

                        Image(systemName: "gamecontroller.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }

                @unknown default:
                    Color(.tertiarySystemGroupedBackground)
                }
            }
            .frame(width: 82, height: 108)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 7) {

                Text(libraryGame.game.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)

                if let released = libraryGame.game.released {
                    Text(released)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let rating = libraryGame.game.rating {
                    Label(
                        "\(rating, specifier: "%.1f")",
                        systemImage: "star.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Spacer(minLength: 2)

                Text(libraryGame.status.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(statusColor.opacity(1))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(statusColor.opacity(0.12))
                    .clipShape(Capsule())
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color(.separator).opacity(0.12), lineWidth: 1)
        }
    }

    private var statusColor: Color {

        switch libraryGame.status {
        case .wishlist:
            return LibraryColors.purple
        case .backlog:
            return LibraryColors.blue
        case .playing:
            return LibraryColors.indigo
        case .completed:
            return .green
        case .abandoned:
            return .secondary
        }
    }
}

// MARK: - Gaming Progress Status Card


private struct StatusCard: View {

    let status: GameStatus
    let gameCount: Int

    private var statusColor: Color {

        switch status {
        case .wishlist:
            return LibraryColors.purple
        case .backlog:
            return LibraryColors.blue
        case .playing:
            return LibraryColors.indigo
        case .completed:
            return .green
        case .abandoned:
            return .secondary
        }
    }

    private var statusIcon: String {

        switch status {
        case .wishlist:
            return "heart.fill"
        case .backlog:
            return "bookmark.fill"
        case .playing:
            return "gamecontroller.fill"
        case .completed:
            return "checkmark.seal.fill"
        case .abandoned:
            return "pause.circle.fill"
        }
    }

    var body: some View {

        HStack(spacing: 16) {

            // Icon
            Image(systemName: statusIcon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(statusColor)
                .frame(width: 50, height: 50)
                .background(statusColor.opacity(0.13))
                .clipShape(RoundedRectangle(cornerRadius: 15))

            // Status information
            VStack(alignment: .leading, spacing: 5) {

                Text(status.rawValue)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text(status.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            // Game count
            VStack(spacing: 2) {

                Text("\(gameCount)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(statusColor)

                Text(gameCount == 1 ? "game" : "games")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: 42)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(statusColor.opacity(0.18), lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 18))
    }
}


// MARK: - Preview

#Preview {
    MyLibraryView()
}
