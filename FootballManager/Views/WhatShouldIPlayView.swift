
import SwiftUI

struct WhatShouldIPlayView: View {

    @State private var recommendations: [GameRecommendation] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let libraryManager = LibraryManager()
    private let openRouterAPIService = OpenRouterAPIService()

    private let blue = Color(red: 0.14, green: 0.29, blue: 0.58)
    private let indigo = Color(red: 0.40, green: 0.46, blue: 0.91)
    private let purple = Color(red: 0.58, green: 0.40, blue: 0.85)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 10) {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundStyle(indigo)

                        Text("What Should I Play?")
                            .font(.title2)
                            .fontWeight(.bold)
                    }

                    Text("Discover your next favorite game with personalized AI recommendations.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // Generate button
                Button {
                    Task {
                        await generateRecommendations()
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "sparkles")

                        Text(
                            recommendations.isEmpty
                            ? "Generate Recommendations"
                            : "Generate New Recommendations"
                        )
                        .fontWeight(.semibold)

                        Spacer()

                        Image(systemName: "arrow.right")
                    }
                    .foregroundStyle(.white)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [blue, indigo, purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(isLoading)
                .opacity(isLoading ? 0.6 : 1)

                // Loading
                if isLoading {
                    VStack(spacing: 14) {
                        ProgressView()
                            .tint(indigo)
                            .scaleEffect(1.3)

                        Text("Finding games for you...")
                            .font(.headline)

                        Text("Analyzing your gaming preferences")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 35)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }

                // Error
                if let errorMessage {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(
                            "Something went wrong",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.red)

                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.red.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                // Initial empty state
                if recommendations.isEmpty && !isLoading && errorMessage == nil {
                    VStack(spacing: 14) {
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 38))
                            .foregroundStyle(indigo)

                        Text("Your next adventure awaits")
                            .font(.headline)

                        Text("Generate personalized recommendations based on the games in your library and your gaming preferences.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 35)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }

                // Recommendations
                if !recommendations.isEmpty {
                    VStack(alignment: .leading, spacing: 14) {

                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Your Recommendations")
                                    .font(.title3)
                                    .fontWeight(.bold)

                                Text("Selected for your gaming taste")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text("\(recommendations.count)")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 38, height: 38)
                                .background(indigo)
                                .clipShape(Circle())
                        }

                        ForEach(
                            Array(recommendations.enumerated()),
                            id: \.element.id
                        ) { index, recommendation in

                            RecommendationCard(
                                recommendation: recommendation,
                                number: index + 1
                            )
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Recommendations")
        .navigationBarTitleDisplayMode(.inline)
    }

    @MainActor
    private func generateRecommendations() async {
        isLoading = true
        errorMessage = nil
        recommendations = []

        do {
            let context = libraryManager.getRecommendationContext()

            recommendations = try await openRouterAPIService.generateRecommendations(
                topGenres: context.topGenres,
                backlogGenres: context.backlogGenres,
                wishlistGenres: context.wishlistGenres,
                existingGameNames: context.existingGameNames
            )

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

// MARK: - Recommendation Card

private struct RecommendationCard: View {

    let recommendation: GameRecommendation
    let number: Int

    private let blue = Color(red: 0.14, green: 0.29, blue: 0.58)
    private let indigo = Color(red: 0.40, green: 0.46, blue: 0.91)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // Number and game title
            HStack(alignment: .top, spacing: 12) {

                Text(String(format: "%02d", number))
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(
                        LinearGradient(
                            colors: [blue, indigo],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 6) {

                    Text(recommendation.gameName)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(recommendation.genre)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(indigo)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(indigo.opacity(0.10))
                        .clipShape(Capsule())
                }

                Spacer(minLength: 0)
            }

            Divider()

            // Description
            VStack(alignment: .leading, spacing: 7) {
                Label("About the game", systemImage: "gamecontroller")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Text(recommendation.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(3)
            }

            // AI reasoning
            VStack(alignment: .leading, spacing: 7) {
                Label("Why this game?", systemImage: "sparkles")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(indigo)

                Text(recommendation.reason)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(3)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(indigo.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

#Preview {
    NavigationStack {
        WhatShouldIPlayView()
    }
}
