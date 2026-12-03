import SwiftUI

struct HomeContentView: View {

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Projeto DDM")
                        .font(.caption)
                        .fontWeight(.bold)
                        .tracking(2)
                        .foregroundStyle(.secondary)

                    Text("Your gaming space.")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Manage your collection, track your progress and discover what to play next.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Main menu
                LazyVGrid(columns: columns, spacing: 16) {

                    DashboardCard(
                        title: "My Library",
                        description: "Explore your game collection.",
                        icon: "books.vertical.fill",
                        color: .blue
                    )

                    DashboardCard(
                        title: "Statistics",
                        description: "Discover your gaming habits.",
                        icon: "chart.bar.fill",
                        color: .green
                    )

                    DashboardCard(
                        title: "What Should I Play?",
                        description: "Find your next adventure.",
                        icon: "shuffle",
                        color: .orange
                    )
                }
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarHidden(true)
    }
}


struct DashboardCard: View {

    let title: String
    let description: String
    let icon: String
    let color: Color

    var body: some View {
        NavigationLink {
            if title == "My Library" {
                MyLibraryView()
            } else if title == "Statistics"{
                StatisticsView()
                
            }else if title == "What Should I Play?" {
                WhatShouldIPlayView()
            } else {
                DestinationView(title: title, icon: icon)
            }
        } label: {
            VStack(alignment: .leading, spacing: 14) {

                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundStyle(color)

                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                HStack {
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .foregroundStyle(color)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 175, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Temporary Destination

    struct DestinationView: View {

        let title: String
        let icon: String

        var body: some View {
            VStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 50))
                    .foregroundStyle(.blue)

                Text(title)
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("This section will be implemented soon.")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

}


