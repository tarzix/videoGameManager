
import SwiftUI

struct StatisticsView: View {
    @State private var savedGames: [LibraryGame] = []
    private let libraryManager = LibraryManager()

    // MARK: - Statistics

    private var totalGames: Int {
        savedGames.count
    }

    private func gamesCount(for status: GameStatus) -> Int {
        savedGames.filter { $0.status == status }.count
    }

    private var completedGames: Int {
        gamesCount(for: .completed)
    }

    private var playingGames: Int {
        gamesCount(for: .playing)
    }

    private var completionRate: Double {
        guard totalGames > 0 else { return 0 }
        return Double(completedGames) / Double(totalGames) * 100
    }

    // MARK: - Gaming Insights

    private var genreDistribution: [(name: String, count: Int)] {
        var counts: [String: Int] = [:]

        for libraryGame in savedGames {
            let genres = Set((libraryGame.game.genres ?? []).map { $0.name })

            for genre in genres {
                counts[genre, default: 0] += 1
            }
        }

        return counts.map { (name: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    private var platformDistribution: [(name: String, count: Int)] {
        var counts: [String: Int] = [:]

        for libraryGame in savedGames {
            let platforms = Set(
                (libraryGame.game.platforms ?? []).map {
                    $0.platform.name
                }
            )

            for platform in platforms {
                counts[platform, default: 0] += 1
            }
        }

        return counts.map { (name: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    // MARK: - View

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Library Overview
                VStack(alignment: .leading, spacing: 16) {
                    Text("Library Overview")
                        .font(.title2)
                        .fontWeight(.bold)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ],
                        spacing: 16
                    ) {
                        StatisticCard(
                            title: "Total Games",
                            value: "\(totalGames)",
                            icon: "gamecontroller.fill",
                            color: .blue
                        )

                        StatisticCard(
                            title: "Completed",
                            value: "\(completedGames)",
                            icon: "checkmark.circle.fill",
                            color: .green
                        )

                        StatisticCard(
                            title: "Playing",
                            value: "\(playingGames)",
                            icon: "play.circle.fill",
                            color: .orange
                        )

                        StatisticCard(
                            title: "Completion Rate",
                            value: "\(Int(completionRate))%",
                            icon: "chart.pie.fill",
                            color: .purple
                        )
                    }
                }

                // Games by Status
                VStack(alignment: .leading, spacing: 16) {
                    Text("Games by Status")
                        .font(.title2)
                        .fontWeight(.bold)

                    VStack(spacing: 16) {
                        ForEach(GameStatus.allCases, id: \.self) { status in
                            HStack {
                                Text(status.rawValue)
                                Spacer()
                                Text("\(gamesCount(for: status))")
                                    .fontWeight(.semibold)
                            }

                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Color.gray.opacity(0.15))

                                    Capsule()
                                        .fill(statusColor(for: status))
                                        .frame(
                                            width: totalGames == 0
                                            ? 0
                                            : geometry.size.width *
                                              CGFloat(gamesCount(for: status)) /
                                              CGFloat(totalGames)
                                        )
                                }
                            }
                            .frame(height: 10)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                // Gaming Insights
                VStack(alignment: .leading, spacing: 16) {
                    Text("Gaming Insights")
                        .font(.title2)
                        .fontWeight(.bold)

                    // Genre Distribution
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Genre Distribution")
                            .font(.headline)

                        if genreDistribution.isEmpty {
                            Text("No genre data available.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(genreDistribution, id: \.name) { genre in
                                DistributionRow(
                                    name: genre.name,
                                    count: genre.count,
                                    maxCount: genreDistribution.first?.count ?? 1,
                                    color: .purple
                                )
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Platform Distribution
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Platform Distribution")
                            .font(.headline)

                        if platformDistribution.isEmpty {
                            Text("No platform data available.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(platformDistribution, id: \.name) { platform in
                                DistributionRow(
                                    name: platform.name,
                                    count: platform.count,
                                    maxCount: platformDistribution.first?.count ?? 1,
                                    color: .blue
                                )
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Statistics")
        .onAppear {
            savedGames = libraryManager.getSavedGames()
        }
    }

    // MARK: - Status Colors

    private func statusColor(for status: GameStatus) -> Color {
        switch status {
        case .wishlist: return .purple
        case .backlog: return .orange
        case .playing: return .blue
        case .completed: return .green
        case .abandoned: return .red
        }
    }
}

// MARK: - Distribution Row

struct DistributionRow: View {
    let name: String
    let count: Int
    let maxCount: Int
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(name)
                    .lineLimit(1)

                Spacer()

                Text("\(count)")
                    .fontWeight(.semibold)
            }

            ProgressView(
                value: Double(count),
                total: Double(maxCount)
            )
            .tint(color)
        }
    }
}

// MARK: - Statistic Card

struct StatisticCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 28, weight: .bold))

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 115, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
