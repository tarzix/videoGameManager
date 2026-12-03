
import Foundation

class LibraryManager {

    private let libraryKey = "savedGames"
    
  
    // Devolve todos os jogos guardados
    func getSavedGames() -> [LibraryGame] {
        guard let data = UserDefaults.standard.data(forKey: libraryKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([LibraryGame].self, from: data)
        } catch {
            print("Error loading saved games: \(error)")
            return []
        }
    }

    // Adiciona um jogo à biblioteca
    func addGame(_ game: RAWGGame) {
        var savedGames = getSavedGames()

        guard !savedGames.contains(where: { $0.id == game.id }) else {
            return
        }

        let libraryGame = LibraryGame(
            game: game,
            status: .backlog
        )

        savedGames.append(libraryGame)
        saveGames(savedGames)
    }
    
    // Remove um jogo da biblioteca
    func removeGame(_ game: RAWGGame) {
        var savedGames = getSavedGames()

        savedGames.removeAll { $0.id == game.id }

        saveGames(savedGames)
    }
    
    // Atualiza o estado de um jogo
    func updateGameStatus(_ game: LibraryGame, to newStatus: GameStatus) {
        var savedGames = getSavedGames()

        guard let index = savedGames.firstIndex(where: { $0.id == game.id }) else {
            return
        }

        savedGames[index].status = newStatus

        saveGames(savedGames)
    }
    
    

func getRecommendationContext() -> (
    topGenres: [String],
    backlogGenres: [String],
    wishlistGenres: [String],
    existingGameNames: [String]
) {
    let savedGames = getSavedGames()

    // Count how many games belong to each genre
    var genreCounts: [String: Int] = [:]

    for savedGame in savedGames {
        for genre in savedGame.game.genres ?? [] {
            genreCounts[genre.name, default: 0] += 1
        }
    }

    // Get the two most common genres in the entire library
    let topGenres = genreCounts
        .sorted {
            if $0.value == $1.value {
                return $0.key < $1.key
            }
            return $0.value > $1.value
        }
        .prefix(2)
        .map { $0.key }

    // Get unique genres from Backlog games
    let backlogGenres = Set(
        savedGames
            .filter { $0.status == .backlog }
            .flatMap { $0.game.genres?.map { $0.name } ?? [] }
    ).sorted()

    // Get unique genres from Wishlist games
    let wishlistGenres = Set(
        savedGames
            .filter { $0.status == .wishlist }
            .flatMap { $0.game.genres?.map { $0.name } ?? [] }
    ).sorted()

    // Get all game names to avoid recommending games already in the library
    let existingGameNames = savedGames.map { $0.game.name }

    return (
        topGenres,
        backlogGenres,
        wishlistGenres,
        existingGameNames
    )
}


    // Guarda a lista de jogos
    private func saveGames(_ games: [LibraryGame]) {
        do {
            let data = try JSONEncoder().encode(games)
            UserDefaults.standard.set(data, forKey: libraryKey)
        } catch {
            print("Error saving games: \(error)")
        }
    }
}
