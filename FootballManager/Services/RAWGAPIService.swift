
import Foundation

class RAWGAPIService {

    // MARK: - Search Games

    func searchGames(name: String) async throws -> [RAWGGame] {

        guard var components = URLComponents(
            string: "\(APIConfig.baseURL)/games"
        ) else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            URLQueryItem(name: "key", value: APIConfig.apiKey),
            URLQueryItem(name: "search", value: name),
            URLQueryItem(name: "page_size", value: "20")
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let (data, response) = try await URLSession.shared.data(for: request)

        // Verificar resposta HTTP
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        // Converter JSON
        let decoder = JSONDecoder()
        let result = try decoder.decode(RAWGSearchResponse.self, from: data)

        return result.results
    }


    // MARK: - Get Game Details

    func getGameDetails(id: Int) async throws -> RAWGGame {

        guard var components = URLComponents(
            string: "\(APIConfig.baseURL)/games/\(id)"
        ) else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            URLQueryItem(name: "key", value: APIConfig.apiKey)
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        let game = try decoder.decode(RAWGGame.self, from: data)

        return game
    }
}


// MARK: - API Response

private struct RAWGSearchResponse: Decodable {
    let results: [RAWGGame]
}


// MARK: - Game Model

struct RAWGGame: Codable, Identifiable {

    let id: Int
    let name: String
    let background_image: String?
    let released: String?
    let rating: Double?
    let metacritic: Int?
    let description_raw: String?
    let genres: [RAWGGenre]?
    let platforms: [RAWGPlatformEntry]?
}


// MARK: - Genre

struct RAWGGenre: Codable, Identifiable {
    let id: Int
    let name: String
}


// MARK: - Platform

struct RAWGPlatformEntry: Codable {
    let platform: RAWGPlatform
}

struct RAWGPlatform: Codable {
    let id: Int
    let name: String
}

enum GameStatus: String, Codable, CaseIterable{
    case wishlist = "Wishlist"
    case backlog = "Backlog"
    case playing = "Playing"
    case completed = "Completed"
    case abandoned = "Abandoned"
    
    var description: String {
            switch self {
            case .wishlist:
                return "Games you want to play in the future."
            case .backlog:
                return "Games you own but haven't started playing yet."
            case .playing:
                return "Games you are currently playing."
            case .completed:
                return "Games you have finished playing."
            case .abandoned:
                return "Games you started but decided not to continue."
            }
        }
}


struct LibraryGame: Codable, Identifiable{
    let game: RAWGGame
    var status: GameStatus
    
    var id: Int{game.id}
}


