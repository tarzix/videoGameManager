import Foundation

class GeminiAPIService {

    private let baseURL = APIConfig.geminiBaseURL
    private let apiKey = APIConfig.geminiAPIKey
    private let model = APIConfig.geminiModel

    func generateText(prompt: String, responseMimeType: String? = nil) async throws -> String {

        let endpoint = "\(baseURL)/models/\(model):generateContent"

        guard let url = URL(string: endpoint) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = GeminiRequest(
        contents: [
            GeminiContent(parts: [
                GeminiPart(text: prompt)
            ])
        ],
        generationConfig: responseMimeType.map {
            GeminiGenerationConfig(responseMimeType: $0)
        }
    )
            request.httpBody = try JSONEncoder().encode(body)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Erro desconhecido"
                throw NSError(
                    domain: "GeminiAPI",
                    code: 1,
                    userInfo: [NSLocalizedDescriptionKey: errorMessage]
                )
            }

            let result = try JSONDecoder().decode(GeminiResponse.self, from: data)

            guard let text = result.candidates?.first?.content?.parts?.first?.text else {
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
    

    Return exclusively a JSON array with this structure:
    [
      {
        "gameName": "Game name",
        "genre": "Game genre",
        "description": "Brief description",
        "reason": "Reason for recommendation"
      }
    ]

    Do not include markdown or any text outside the JSON array.
    """

    let responseText = try await generateText(
        prompt: prompt,
        responseMimeType: "application/json"
    )

    guard let data = responseText.data(using: .utf8) else {
        throw URLError(.cannotDecodeContentData)
    }

    let recommendations = try JSONDecoder().decode(
        [GameRecommendation].self,
        from: data
    )

    guard recommendations.count == 5 else {
        throw NSError(
            domain: "GeminiAPI",
            code: 2,
            userInfo: [
                NSLocalizedDescriptionKey:
                    "Gemini did not return exactly 5 recommendations."
            ]
        )
    }

    return recommendations
}



}

// MARK: - Request models

private struct GeminiRequest: Encodable {
    let contents: [GeminiContent]
    let generationConfig: GeminiGenerationConfig?
}

private struct GeminiContent: Encodable {
    let parts: [GeminiPart]
}

private struct GeminiPart: Encodable {
    let text: String
}

// MARK: - Response models

private struct GeminiResponse: Decodable {
    let candidates: [GeminiCandidate]?
}

private struct GeminiCandidate: Decodable {
    let content: GeminiContentResponse?
}

private struct GeminiContentResponse: Decodable {
    let parts: [GeminiPartResponse]?
}

private struct GeminiPartResponse: Decodable {
    let text: String?
}

private struct GeminiGenerationConfig: Encodable {
    let responseMimeType: String
}