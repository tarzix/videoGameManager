import Foundation

struct GameRecommendation: Codable, Identifiable {
    
    let gameName: String
    let genre: String
    let description: String
    let reason: String

    var id: String { gameName }
}
