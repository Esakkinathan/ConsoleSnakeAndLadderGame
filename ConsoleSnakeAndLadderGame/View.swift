//
//  View.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 17/12/25.
//
import Foundation

protocol PresenterProtocol {
    func didReceivedPlayerCount(_ input: String)
    func didReceivedModeChoice(_ input: String)
    func didReceivedMenuChoice(_ input: String)
    func didRequestToQuit()
    func didRequestToRollDice()
    func didReceivedPlayerName(for id: PlayerId , playerName: String)
    func didReceviedToSaveGame()
    func didReceivedToNotSaveGame()
}

class View: ViewProtocol {
    var presenter: PresenterProtocol
    
    init(presenter: PresenterProtocol) {
        self.presenter = presenter
    }
    
    func showPlayersSummary(players: [Player]) {
        print("\n-----Summary-----")
        for player in players {
            print("\(player) " + (player.hasWon ? "has finished the game...!" : "currently at \(player.position)"))
        }
        print("\n")
    }
    
    func showWinners(winners: [Player]) {
        print("\n----Winners----")
        winners.forEach{
            print("\($0) rolled \(Symbol.dice) for \($0.rolledDiceCount) times, secured position: \($0.winningOrder!) ")
        }
    }
    
    func showMessage(_ message: String) {
        print(message)
    }
    
    func showWinnerVsLoser(winner: Player, loser: Player) {
        print("\n-----Result-----")
        print("\(winner) Won the Game...! rolled \(Symbol.dice) for \(winner.rolledDiceCount) times.")
        print("\(loser) Lost the Game...! rolled \(Symbol.dice) for \(loser.rolledDiceCount) times.")
    }
    
    func showBoard(board: [[String]]) {
        board.forEach {
            $0.forEach{
                print($0, terminator: "")
            }
            print("\n")
        }
    }
    
    func readNumberOfPlayers() {
        print("Enter Number Players (Max: 4)")
        if let input = readLine() {
            presenter.didReceivedPlayerCount(input)
        }
    }
    
    func readGameModeChoice() {
        print("Enter your choice: ")
        if let input = readLine(){
            presenter.didReceivedModeChoice(input)
        }
    }

    func readToSaveGame() {
        print("Press y to save the game and n to not save the game")
        if let input = readLine() {
            switch input.lowercased() {
            case "y":
                presenter.didReceviedToSaveGame()
            default :
                presenter.didReceivedToNotSaveGame()
            }
        }

    }
    
    func readPlayerName(id: PlayerId) {
        print("Enter Player \(id) Name: ")
        if let input = readLine() {
            presenter.didReceivedPlayerName(for: id, playerName: input)
        }
    }
    
    func readMenuChoice() {
        print("Enter your choice: ")
        if let input = readLine() {
            presenter.didReceivedMenuChoice(input)
        }
    }

    
    func showToRollDiceOrQuit(player: Player) {
        print("\(player) press enter to roll the \(Symbol.dice)! or press \'Q\' and enter to quit")
        if let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() {
            if input == "Q" {
                presenter.didRequestToQuit()
            } else {
                presenter.didRequestToRollDice()
            }
        }
    }
}
