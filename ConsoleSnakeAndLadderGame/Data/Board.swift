//
//  Board.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 17/12/25.
//

protocol Dice {
    var minValue: Int { get }
    var maxValue: Int { get }
    
    func roll() -> Int
}

class GameDice: Dice {
    var minValue: Int = 1
    var maxValue: Int = 6
    
    func roll() -> Int {
        return Int.random(in: minValue...maxValue)
    }
}

class Board {
    var cellCount = 100
    let size = 10
    let items: [Int: BoardItem]
    
    
    init(items: [Int : BoardItem]) {
        self.items = items
    }
    
    func bounceBack(position: Int) -> Int {
        var movedPosition = position
        if position > cellCount {
            movedPosition = (cellCount * 2) - movedPosition
        }
        return movedPosition
    }
    
    func getIfBoardItemPresent(from position: Int) -> BoardItem? {
        if let item = items[position] {
            return item
        }
        return nil
    }
}
