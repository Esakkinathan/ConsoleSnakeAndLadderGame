//
//  DataStorage.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 19/12/25.
//
import SQLite3
import Foundation

protocol DataStorage {
    
    func saveCurrentGame(players: [Player], gameMode: GameMode, playerIndex: Int) async
    func deleteSavedGame() async
    func getSavedGameMode() -> GameMode?
    func getSavedPlayers() -> [Player]
    func getPlayerIndex() -> Int
}


class GameDataStorage: DataStorage {
    private var db: OpaquePointer?
    
    func getDBPath() -> String {
        let cwd = FileManager.default.currentDirectoryPath
        return (cwd as NSString).appendingPathComponent("snakeLadderGame.db")
    }

    init() {
        let path = getDBPath()
        
        if sqlite3_open(path, &db) == SQLITE_OK {
            createTable()
        }
    }
    
    deinit {
        sqlite3_close(db)
    }
    
    func createTable() {
        let createGameMode = """
            CREATE TABLE IF NOT EXISTS game(
            id INTEGER PRIMARY KEY,
            mode TEXT,
            playerIndex INTEGER
            );
            """
        let createPlayer = """
            CREATE TABLE IF NOT EXISTS players(
            id INTEGER PRIMARY KEY,
            playerId TEXT,
            name TEXT,
            position INTEGER,
            winningOrder INTEGER,
            rolledDiceCount INTEGER
            );
            """
        sqlite3_exec(db, createGameMode, nil, nil, nil)
        sqlite3_exec(db, createPlayer, nil, nil, nil)
    }
    
    func insertIntoGame(mode: String, index playerIndex: Int) {
        let sql = "INSERT INTO game(mode, playerIndex) VALUES(?,?);"
        var stmt: OpaquePointer?
        sqlite3_prepare(db, sql, -1, &stmt, nil)
        sqlite3_bind_text(stmt, 1, ("\(mode)" as NSString).utf8String, -1, nil)
        sqlite3_bind_int(stmt, 2, Int32(playerIndex))
        sqlite3_step(stmt)
        sqlite3_finalize(stmt)
    }
    
    func insertPlayer(_ player: Player) {
        let sql = """
            INSERT INTO players
            (playerId, name, position, winningOrder, rolledDiceCount)
            VALUES(?, ?, ?, ?, ?);
            """
        var stmt: OpaquePointer?
        sqlite3_prepare(db, sql, -1, &stmt, nil)
        sqlite3_bind_text(stmt, 1, ("\(player.id)" as NSString).utf8String, -1, nil)
        sqlite3_bind_text(stmt, 2, (player.name as NSString).utf8String, -1, nil)
        sqlite3_bind_int(stmt, 3, Int32(player.position))
        if let order = player.winningOrder {
            sqlite3_bind_int(stmt, 4, Int32(order))
        } else {
            sqlite3_bind_null(stmt, 4)
        }
        sqlite3_bind_int(stmt, 5, Int32(player.rolledDiceCount))
        sqlite3_step(stmt)
        sqlite3_finalize(stmt)
    }
    
    func deleteSavedGame() async {
        sqlite3_exec(db, "DELETE FROM players;", nil, nil, nil)
        sqlite3_exec(db, "DELETE FROM game;", nil, nil, nil)
    }
    
    func saveCurrentGame(players: [Player], gameMode: GameMode, playerIndex: Int) async {
        sqlite3_exec(db, "BEGIN TRANSACTION", nil, nil, nil)

        await deleteSavedGame()
        let mode = "\(gameMode)"
        insertIntoGame(mode: mode,index: playerIndex)

        for player in players {
            insertPlayer(player)
        }
        sqlite3_exec(db, "COMMIT", nil, nil, nil)
    }
    func getSavedGameMode() -> GameMode? {

        let sql = "SELECT mode FROM game LIMIT 1;"
        var stmt: OpaquePointer?

        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {

            if sqlite3_step(stmt) == SQLITE_ROW {

                let modeString = String(cString: sqlite3_column_text(stmt, 0))
                sqlite3_finalize(stmt)

                return GameMode.valueOf(modeString)
            }
        }

        sqlite3_finalize(stmt)
        return nil
    }
    
    func getPlayerIndex() -> Int {

        let sql = "SELECT playerIndex FROM game LIMIT 1;"
        var stmt: OpaquePointer?
        var playerIndex = 0
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {

            if sqlite3_step(stmt) == SQLITE_ROW {
                playerIndex = Int(sqlite3_column_int(stmt, 0))
                sqlite3_finalize(stmt)
                
            }
        }
        return playerIndex

    }

    func getSavedPlayers() -> [Player] {

        let sql = """
        SELECT playerId, name, position, winningOrder, rolledDiceCount
        FROM players;
        """

        var stmt: OpaquePointer?
        var players: [Player] = []

        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {

            while sqlite3_step(stmt) == SQLITE_ROW {

                let idString = String(cString: sqlite3_column_text(stmt, 0))
                let name = String(cString: sqlite3_column_text(stmt, 1))
                let position = Int(sqlite3_column_int(stmt, 2))
                let orderValue = sqlite3_column_type(stmt, 3) == SQLITE_NULL
                    ? nil
                    : Int(sqlite3_column_int(stmt, 3))
                let rolledDiceCount = Int(sqlite3_column_int(stmt, 4))
                let playerId = PlayerId.valueOf(id: idString)
                let player = Player(id: playerId ?? PlayerId.A, name: name)

                player.position = position
                player.winningOrder = orderValue
                player.rolledDiceCount = rolledDiceCount

                players.append(player)
            }
        }

        sqlite3_finalize(stmt)
        return players
    }

}

