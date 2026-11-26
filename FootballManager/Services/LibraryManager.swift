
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
