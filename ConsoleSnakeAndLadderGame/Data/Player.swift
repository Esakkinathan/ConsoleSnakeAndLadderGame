//
//  Player.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 17/12/25.
//
import Foundation

enum PlayerId: CaseIterable {
    case A, B, C, D, X
    static var defaultPlayerId: PlayerId {
        return .A
    }
    static var botId: PlayerId {
        return .X
    }
    static func valueOf(id: String) -> PlayerId? {
        switch id {
        case "A" :
            return .A
        case "B" :
            return .B
        case "C" :
            return .C
        case "D" :
            return .D
        case "X" :
            return .X
        default:
            return nil
        }
    }
}

@propertyWrapper
struct Capitalized {
    private var value: String = ""

    var wrappedValue: String {
        get { value }
        set { value = newValue.capitalized }
    }

    init(wrappedValue: String) {
        self.wrappedValue = wrappedValue
    }
}

@propertyWrapper
struct FixedRange {
    private var value: Int
    private var range: ClosedRange<Int>
    
    init(wrappedValue: Int,range: ClosedRange<Int>) {
        self.range = range
        self.value = min(max(range.lowerBound,wrappedValue), range.upperBound)
    }
    var wrappedValue: Int {
        get {
            return value
        } set {
            value = min(max(range.lowerBound,newValue), range.upperBound)
        }
    }
}

class Player: CustomStringConvertible {
    var id: PlayerId
    @Capitalized var name: String
    @FixedRange(range: 0...100) var position: Int = 0
    var winningOrder: Int? = nil
    var rolledDiceCount: Int = 0
    
    var hasWon: Bool {
        return winningOrder != nil
    }
    
    var hasStarted: Bool {
        return position != 0
    }
    
    var description: String {
        return "Player \(id): \(name)"
    }
    
    init(id: PlayerId, name: String) {
        self.id = id
        self.name = name
    }
    
    func move(to newPosition: Int) {
        position = newPosition
    }
}
