//
//  Data.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 17/12/25.
//
// change with lazy property

import Foundation

enum Symbol {
    static let dice = "🎲"
    static let empty = "⬜️"
}

enum GameMode: CaseIterable {
    case vsBot
    case vsPlayer
    
    var introMessage: String {
        switch self {
        case .vsBot :
            return "1 Player vs Computer"
        case .vsPlayer:
            return "Player vs Player (Max 4 allowed)"
        }
    }
    
    static func valueOf(_ input: String) -> GameMode?{
        switch input{
        case "vsPlayer" :
            return .vsPlayer
        case "vsBot" :
            return .vsBot
        default:
            return nil
        }
    }

}

enum ResultState {
    case skipped
    case ladder
    case snake
    case normal
    
    var message: String {
        switch self{
        case .skipped:
            return "needs value 1 to start the game "
        case .snake:
            return "hit by snake 🐍 moved"
        case .ladder:
            return "get a 🪜 to climb moved"
        case .normal:
            return "moved"
        }
    }
}

struct ResultSet {
    var playerInfo: String
    var from: Int
    var diceRolledValue: Int
    var moveResult: MoveResult
}

struct MoveResult {
    let state: ResultState
    let toPosition: Int?
}

protocol GameProtocol {
    var mode: GameMode! {get set}
    var isGameOver: Bool {get}
    var isBot: Bool {get}
    func addPlayer(_ player: Player)
    func playTurn()
    func findWinners() -> [Player]
    func renderBoard() -> [[String]]
    func getCurrentPlayer() -> Player
    func getPlayers() -> [Player]
    func getPlayerIndex() -> Int
    func setPlayerIndex(_ position: Int)
}

class Game: GameProtocol {
    
    private var players: [Player] = []
    private var dice: Dice = GameDice()
    var board: Board
    var mode: GameMode!
    private var currentPlayerIndex: Int = 0
    weak var presenter: GameOutput?
    
    private var playersWon: Int {
        players.filter {
            $0.hasWon
        }.count
    }
    
    var isGameOver: Bool {
        switch mode {
        case .vsBot:
            return players.contains{ $0.hasWon }
        case .vsPlayer:
            return playersWon == players.count
        default:
            return false
        }
    }
    
    var isBot: Bool {
        return mode == GameMode.vsBot && getCurrentPlayer().id == PlayerId.botId
    }
    
    init(board: Board) {
        self.board = board
    }
    
    func playTurn() {
        let player = getCurrentPlayer()
        let rolls = performRolls(for: player)
        player.rolledDiceCount += rolls
        updateCurrentPlayerIndex()
    }
    
    private func performRolls(for player: Player) -> Int {
        var rolls = 0
        var canRoll = true

        while canRoll && rolls < 3 {
            rolls += 1
            canRoll = handleSingleRollAndCheckRollAgain(for: player)
        }
        return rolls
    }
    
    private func handleSingleRollAndCheckRollAgain(for player: Player) -> Bool {
        let fromPosition = player.position
        let rolledValue = dice.roll()

        let moveResult = movePlayer(
            player: player,
            rolledValue: rolledValue
        )

        presenter?.showResultOfPlayerTurn(
            resultSet: ResultSet(
                playerInfo: player.description,
                from: fromPosition,
                diceRolledValue: rolledValue,
                moveResult: moveResult
            )
        )

        if checkIfWonAndSetWinningOrder(for: player) {
            return false
        }

        return  rolledValue == dice.maxValue
    }
    
    
    private func movePlayer(player: Player, rolledValue: Int) -> MoveResult {

        guard player.hasStarted || rolledValue == dice.minValue else {
            return MoveResult(state: .skipped, toPosition: nil)
        }

        var position = player.position + rolledValue
        position = board.bounceBack(position: position)

        if let item = board.getIfBoardItemPresent(from: position) {
            position = item.end
            let state: ResultState = item is Snake ? .snake : .ladder
            player.move(to: position)
            return MoveResult(state: state, toPosition: position)
        }

        player.move(to: position)
        return MoveResult(state: .normal, toPosition: position)
    }
    
    private func updateCurrentPlayerIndex() {
        guard !isGameOver else { return }
        repeat {
            currentPlayerIndex = (currentPlayerIndex + 1) % players.count
        } while players[currentPlayerIndex].hasWon
    }
    
    private func checkIfWonAndSetWinningOrder(for player: Player) -> Bool{
        if player.position == board.cellCount {
            player.winningOrder = playersWon + 1
            return true
        }
        return false
    }
        
    func renderBoard() -> [[String]]{
        let cellWidth = 8
        
        var playerSymbolsAtPosition: [Int: String] = [:]
        
        for player in players where !player.hasWon {
            let pos = player.position
            playerSymbolsAtPosition[pos, default: ""] += "\(player.id) "
        }
        var grid: [[String]] = []
        let cols = (0..<board.size)
        let rows = cols.reversed()
        for row in rows {
            
            var cells: [String] = []
            
            for col in cols {
                
                let position = row * board.size + col + 1
                var cellSymbol: String = "\(position)"
                if let item = board.items[position] {
                    cellSymbol += item.symbol + "\(item.end)"
                }
                else if let playerSymbol = playerSymbolsAtPosition[position] {
                    cellSymbol += playerSymbol
                }
                else {
                    cellSymbol += Symbol.empty
                }
                
                cells.append(cellSymbol.padding(toLength: cellWidth, withPad: " ", startingAt: 0))
            }
            
            if row % 2 != 0 {
                cells.reverse()
            }
            grid.append(cells)
        }
        return grid
    }
}

extension Game {
    func getPlayerIndex() -> Int {
        return currentPlayerIndex
    }
    
    func setPlayerIndex(_ position: Int) {
        currentPlayerIndex = position
    }
    
    func addPlayer(_ player: Player) {
        players.append(player)
    }
    
    func getCurrentPlayer() -> Player {
        return players[currentPlayerIndex]
    }
    
    func getPlayers() -> [Player] {
        return players
    }
    
    func findWinners() -> [Player] {
        return players.sorted {
            $0.winningOrder ?? Int.max < $1.winningOrder ?? Int.max
        }
    }
    
}

