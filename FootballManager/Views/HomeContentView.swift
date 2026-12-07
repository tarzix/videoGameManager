
import SwiftUI

// MARK: - App Colors

private enum AppColors {

    static let navy = Color(red: 0.067, green: 0.094, blue: 0.153)
    static let blue = Color(red: 0.14, green: 0.29, blue: 0.58)
    static let indigo = Color(red: 0.40, green: 0.46, blue: 0.91)
    static let purple = Color(red: 0.58, green: 0.40, blue: 0.85)
}

// MARK: - Home Content View

struct HomeContentView: View {

    @State private var libraryGames: [LibraryGame] = []

    private let libraryManager = LibraryManager()

    var body: some View {

        ScrollView {
            VStack(alignment: .leading, spacing: 28) {

                // MARK: - Header

                ZStack(alignment: .leading) {

                    LinearGradient(
                        colors: [
                            AppColors.navy,
                            AppColors.blue,
                            AppColors.indigo.opacity(0.9)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Decorative controller icon
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 115))
                        .foregroundStyle(.white.opacity(0.09))
                        .rotationEffect(.degrees(-15))
                        .offset(x: 185, y: 35)

                    VStack(alignment: .leading, spacing: 12) {

                        Text("VIDEO GAME MANAGER")
                            .font(.caption.weight(.bold))
                            .tracking(1.8)
                            .foregroundStyle(.white.opacity(0.7))

                        Text("Your gaming space.")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(.white)

                        Text("Manage your collection, track your progress and discover what to play next.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(24)
                }
                .frame(maxWidth: .infinity, minHeight: 190)
                .clipShape(RoundedRectangle(cornerRadius: 26))

                // MARK: - Library Preview

                VStack(alignment: .leading, spacing: 14) {

                    HStack {
                        Text("From your library")
                            .font(.title3.weight(.bold))

                        Spacer()

                        NavigationLink {
                            MyLibraryView()
                        } label: {
                            HStack(spacing: 4) {
                                Text("See all")
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                            }
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(AppColors.indigo)
                        }
                    }

                    if libraryGames.isEmpty {

                        HStack(spacing: 14) {

                            Image(systemName: "gamecontroller")
                                .font(.title2)
                                .foregroundStyle(AppColors.indigo)
                                .frame(width: 48, height: 48)
                                .background(AppColors.indigo.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Your collection is waiting!")
                                    .font(.subheadline.weight(.semibold))

                                Text("Add games to your library to see them here.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                    } else {

                        ScrollView(.horizontal, showsIndicators: false) {

                            HStack(alignment: .top, spacing: 14) {

                                ForEach(Array(libraryGames.prefix(6))) { libraryGame in

                                    GameCoverCard(game: libraryGame.game)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                // MARK: - Main Menu

                VStack(alignment: .leading, spacing: 14) {

                    Text("Explore")
                        .font(.title3.weight(.bold))

                    VStack(spacing: 12) {

                        DashboardCard(
                            title: "My Library",
                            description: "Explore your game collection.",
                            icon: "books.vertical.fill",
                            color: AppColors.indigo
                        )

                        DashboardCard(
                            title: "Statistics",
                            description: "Discover your gaming habits.",
                            icon: "chart.bar.fill",
                            color: AppColors.purple
                        )

                        DashboardCard(
                            title: "What Should I Play?",
                            description: "Find your next adventure.",
                            icon: "sparkles",
                            color: AppColors.blue
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarHidden(true)
        .onAppear {
            libraryGames = libraryManager.getSavedGames()
        }
    }
}

// MARK: - Game Cover Card

struct GameCoverCard: View {

    let game: RAWGGame

    var body: some View {

        VStack(alignment: .leading, spacing: 7) {

            AsyncImage(url: URL(string: game.background_image ?? "")) { phase in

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
            .frame(width: 105, height: 140)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(game.name)
                .font(.caption.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .frame(width: 105, alignment: .leading)
        }
    }
}

// MARK: - Dashboard Card

struct DashboardCard: View {

    let title: String
    let description: String
    let icon: String
    let color: Color

    var body: some View {

        NavigationLink {

            switch title {

            case "My Library":
                MyLibraryView()

            case "Statistics":
                StatisticsView()

            case "What Should I Play?":
                WhatShouldIPlayView()

            default:
                DestinationView(title: title, icon: icon)
            }

        } label: {

            HStack(spacing: 16) {

                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 50, height: 50)
                    .background(color.opacity(0.13))
                    .clipShape(RoundedRectangle(cornerRadius: 15))

                VStack(alignment: .leading, spacing: 5) {

                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(color.opacity(0.12), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Temporary Destination

struct DestinationView: View {

    let title: String
    let icon: String

    var body: some View {

        VStack(spacing: 16) {

            Image(systemName: icon)
                .font(.system(size: 50))
                .foregroundStyle(AppColors.indigo)

            Text(title)
                .font(.largeTitle.weight(.bold))

            Text("This section will be implemented soon.")
                .foregroundStyle(.secondary)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
