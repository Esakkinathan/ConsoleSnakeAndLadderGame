//
//  BoardItem.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 17/12/25.
//

protocol BoardItem {
    var start: Int { get }
    var end: Int { get }
    var symbol: String { get }
    func isTriggered(at position: Int) -> Bool
}

struct Ladder: BoardItem {
    var start: Int
    var end: Int
    var symbol: String { "🪜" }
    func isTriggered(at position: Int) -> Bool {
        return position == start
    }
}

struct Snake: BoardItem {
    var start: Int
    var end: Int
    var symbol: String { "🐍" }
    func isTriggered(at position: Int) -> Bool {
        return position == start
    }
}

