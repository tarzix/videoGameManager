
import SwiftUI

struct WhatShouldIPlayView: View {

    @State private var recommendations: [GameRecommendation] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let libraryManager = LibraryManager()
    private let geminiService = GeminiAPIService()

    var body: some View {
        VStack(spacing: 20) {

            Button {
                Task {
                    await generateRecommendations()
                }
            } label: {
                HStack {
                    Image(systemName: "sparkles")
                    Text("Generate Recommendations")
                }
            }
            .disabled(isLoading)

            if isLoading {
                ProgressView("Finding games for you...")
            }

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
            }

            List(recommendations) { recommendation in
                VStack(alignment: .leading, spacing: 8) {
                    Text(recommendation.gameName)
                        .font(.headline)

                    Text(recommendation.genre)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(recommendation.description)

                    Text("Why this game?")
                        .font(.subheadline)
                        .bold()

                    Text(recommendation.reason)
                }
                .padding(.vertical, 8)
            }
        }
        .padding()
        .navigationTitle("What Should I Play?")
    }

    @MainActor
    private func generateRecommendations() async {
        isLoading = true
        errorMessage = nil
        recommendations = []

        do {
            let context = libraryManager.getRecommendationContext()

            recommendations = try await geminiService.generateRecommendations(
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
