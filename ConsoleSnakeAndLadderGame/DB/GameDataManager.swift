//
//  DataManager.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 19/12/25.
//

protocol DataManager {
    func add(gameData: GameData) async
    func delete() async
    func load() async -> GameData?
}

class GameDataManager: DataManager {
    
    var dataStorage: DataStorage
    
    init(dataStorage: DataStorage) {
        self.dataStorage = dataStorage
    }
    
    func add(gameData: GameData) async {
        await dataStorage.saveCurrentGame(players: gameData.players, gameMode: gameData.mode, playerIndex: gameData.playerIndex)
    }
    func delete() async {
        await dataStorage.deleteSavedGame()
    }
    func load() async -> GameData? {
        guard let mode = dataStorage.getSavedGameMode() else {
            return nil
        }

        return GameDataParser.parse(
            players: dataStorage.getSavedPlayers(),
            mode: mode,
            playerIndex: dataStorage.getPlayerIndex()
        )
    }
}

