import Foundation

class GeminiAPIService {

    private let baseURL = APIConfig.geminiBaseURL
    private let apiKey = APIConfig.geminiAPIKey
    private let model = APIConfig.geminiModel

    func generateText(prompt: String) async throws -> String {

        let endpoint = "\(baseURL)/models/\(model):generateContent"

        guard let url = URL(string: endpoint) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = GeminiRequest(contents: [
            GeminiContent(parts: [
                GeminiPart(text: prompt)
            ])
        ])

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
}

// MARK: - Request models

private struct GeminiRequest: Encodable {
    let contents: [GeminiContent]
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