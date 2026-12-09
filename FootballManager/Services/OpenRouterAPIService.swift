
import Foundation

class OpenRouterAPIService {

    private let baseURL = APIConfig.openRouterBaseURL
    private let apiKey = APIConfig.openRouterAPIKey
    private let model = APIConfig.openRouterModel

    func generateText(prompt: String) async throws -> String {

        let endpoint = "\(baseURL)/chat/completions"

        guard let url = URL(string: endpoint) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "Bearer \(apiKey)",
            forHTTPHeaderField: "Authorization"
        )
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        let body = OpenRouterRequest(
            model: model,
            messages: [
                OpenRouterMessage(
                    role: "user",
                    content: prompt
                )
            ],
            responseFormat: OpenRouterResponseFormat(type: "json_object")
        )

        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {

            let errorMessage = String(
                data: data,
                encoding: .utf8
            ) ?? "Unknown error"

            throw NSError(
                domain: "OpenRouterAPI",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey: errorMessage
                ]
            )
        }

        let result = try JSONDecoder().decode(
            OpenRouterResponse.self,
            from: data
        )

        guard let text = result.choices.first?.message.content else {
            throw URLError(.cannotParseResponse)
        }

        return text
    }

    func generateRecommendations(
        topGenres: [String],
        backlogGenres: [String],
        wishlistGenres: [String],
        existingGameNames: [String]
    ) async throws -> [GameRecommendation] {

        let prompt = """
        You are a video game recommendation assistant.

        Recommend exactly 5 real video games based on the following information.

        The user's two most common library genres:
        \(topGenres.prefix(2).joined(separator: ", "))

        Genres represented in the user's Backlog:
        \(backlogGenres.joined(separator: ", "))

        Genres represented in the user's Wishlist:
        \(wishlistGenres.joined(separator: ", "))

        Games already in the user's library (DO NOT recommend these):
        \(existingGameNames.joined(separator: ", "))

        Instructions:
        - Focus on genres represented in the Backlog and Wishlist.
        - Use the two most common library genres as additional preference context.
        - Recommend exactly 5 different, real video games.
        - Do not recommend games already present in the library.
        - Provide a brief description and explain why each game suits the user.

        Return exclusively a JSON object with this structure:
        {
          "recommendations": [
            {
              "gameName": "Game name",
              "genre": "Game genre",
              "description": "Brief description",
              "reason": "Reason for recommendation"
            }
          ]
        }

        Do not include markdown or any text outside the JSON object.
        """

        let responseText = try await generateText(prompt: prompt)

        guard let data = responseText.data(using: .utf8) else {
            throw URLError(.cannotDecodeContentData)
        }

        let result = try JSONDecoder().decode(
            OpenRouterRecommendationsResponse.self,
            from: data
        )

        let recommendations = result.recommendations

        guard recommendations.count == 5 else {
            throw NSError(
                domain: "OpenRouterAPI",
                code: 2,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "The model did not return exactly 5 recommendations."
                ]
            )
        }

        return recommendations
    }
}

// MARK: - Request models

private struct OpenRouterRequest: Encodable {
    let model: String
    let messages: [OpenRouterMessage]
    let responseFormat: OpenRouterResponseFormat

    enum CodingKeys: String, CodingKey {
        case model
        case messages
        case responseFormat = "response_format"
    }
}

private struct OpenRouterMessage: Encodable {
    let role: String
    let content: String
}

private struct OpenRouterResponseFormat: Encodable {
    let type: String
}

// MARK: - Response models

private struct OpenRouterResponse: Decodable {
    let choices: [OpenRouterChoice]
}

private struct OpenRouterChoice: Decodable {
    let message: OpenRouterMessageResponse
}

private struct OpenRouterMessageResponse: Decodable {
    let content: String?
}

private struct OpenRouterRecommendationsResponse: Decodable {
    let recommendations: [GameRecommendation]
}
