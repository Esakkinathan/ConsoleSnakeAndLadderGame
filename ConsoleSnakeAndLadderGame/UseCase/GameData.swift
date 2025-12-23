//
//  GameData.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 22/12/25.
//

struct GameData {
    let players: [Player]
    let mode: GameMode
    let playerIndex: Int
}

struct GameDataParser {
    static func parse(players: [Player], mode: GameMode, playerIndex: Int) -> GameData {
        return GameData(players: players, mode: mode, playerIndex: playerIndex)
    }
}
