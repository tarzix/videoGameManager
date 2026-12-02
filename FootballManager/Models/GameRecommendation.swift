import Foundation

struct GameRecommendation: Codable, Identifiable {
    let id: Int
    let gameName: String
    let genre: String
    let description: String
    let reason: String
}
