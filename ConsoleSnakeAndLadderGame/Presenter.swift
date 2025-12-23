//
//  Presenter.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 17/12/25.
//

import Foundation

protocol ViewProtocol: AnyObject {
    func showPlayersSummary(players: [Player])
    func showWinners(winners: [Player])
    func showWinnerVsLoser(winner: Player, loser: Player)
    func showBoard(board: [[String]])
    func showMessage(_ message: String)
    
    func readMenuChoice()
    func readGameModeChoice()
    func readToSaveGame()
    func readNumberOfPlayers()
    func readPlayerName(id: PlayerId)
    func showToRollDiceOrQuit(player: Player)
    
}

enum Menu: CaseIterable {
    case newGame
    case cotinuePreviousGame
    case exit
    
    var introMessage: String {
        switch self {
        case .newGame:
            return "New Game"
        case .cotinuePreviousGame:
            return "Continue Previous Game"
        case .exit:
            return "Exit"
        }
    }
}

protocol GameOutput: AnyObject{
    func showResultOfPlayerTurn(resultSet: ResultSet)
}


protocol GamePresenter {
    var view: ViewProtocol? { get set }
    var game: GameProtocol { get set }
    var userMenuChoice: Menu? { get set }
    func run() async 
    func quit()
}

class SnakeAndLadderPresenter: GamePresenter {
    var game: GameProtocol
    weak var view:  ViewProtocol?
    var userMenuChoice: Menu?
    var addGameUseCase: AddGameUseCase
    var deleteGameUseCase: DeleteGameUseCase
    var loadGameUseCase: LoadGameUseCase
    
    
    init(game: GameProtocol, addGameUseCase: AddGameUseCase, deleteGameUseCase: DeleteGameUseCase, loadGameUseCase: LoadGameUseCase) {
        self.game = game
        self.addGameUseCase = addGameUseCase
        self.deleteGameUseCase = deleteGameUseCase
        self.loadGameUseCase = loadGameUseCase
    }
    
    func run() async {
        var text = "-----Snakes And Ladders Game-----\n"
        for (index,menu) in Menu.allCases.enumerated() {
            text += "\(index+1). \(menu.introMessage)\n"
        }
        view?.showMessage(text)
        view?.readMenuChoice()
        
        switch userMenuChoice {
        case .newGame:
            startNewGame()
        case .cotinuePreviousGame:
            await resumeOldGame()
        case .exit:
            quit()
        default:
            view?.showMessage("Invalid Choice")
            quit()
        }
        continueGameAfterSetUp()

    }
    
    func resumeOldGame() async {
        let closure = await loadGameUseCase.execute()
        closure(self)
        
    }
    
    func startNewGame() {
        setUpGameMode()
        setUpPlayers()
    }
    
    func continueGameAfterSetUp() {
        startGameLoop()
        showWinners()
        let semaphore = DispatchSemaphore(value: 0)
        Task {
            await deleteGameUseCase.execute()
            semaphore.signal()
        }
        semaphore.wait()
    }
    
    private func setUpGameMode() {
        var text = "-----Game Modes-----\n"
        let gameMode = GameMode.allCases
        for (index, mode) in gameMode.enumerated() {
            text += "\(index + 1). \(mode.introMessage)\n"
        }
        view?.showMessage(text)
        view?.readGameModeChoice()
    }
    
    private func setUpPlayers() {
        guard let mode = game.mode else {
            return
        }
        switch mode {
        case .vsBot:
            view?.readPlayerName(id: PlayerId.defaultPlayerId)
            game.addPlayer(Player(id: PlayerId.botId, name: "Bot"))
        case .vsPlayer:
            view?.readNumberOfPlayers()
        }
    }
    
    private func startGameLoop() {
        
        while !game.isGameOver {
            
            if !game.isBot {
                view?.showToRollDiceOrQuit(player: game.getCurrentPlayer())
            }
            
            game.playTurn()
                        
            view?.showPlayersSummary(players:game.getPlayers())
            view?.showBoard(board: game.renderBoard())
        }
        
    }
    
    private func showWinners() {
        let players = game.findWinners()
        switch game.mode! {
        case .vsBot:
            let winner = players.first!
            let loser = players.last!
            view?.showWinnerVsLoser(winner: winner, loser: loser)
        case .vsPlayer:
            view?.showWinners(winners: players)
        }
    }
    
    func saveGame() {
        let gameData = GameDataParser.parse(players: game.getPlayers(), mode: game.mode, playerIndex: game.getPlayerIndex())
        let semaphore = DispatchSemaphore(value: 0)
        Task {
            let closure = await addGameUseCase.execute(request: gameData)
            closure(self)
            semaphore.signal()
        }
        semaphore.wait()
        quit()
    }
    func quit(){
        view?.showMessage("\n-----Game Ends-----\nThank You For Playing")
        exit(0)
    }
}

extension SnakeAndLadderPresenter: PresenterProtocol {
    
    func didReceivedModeChoice(_ input: String) {
        do {
            let gameMode = GameMode.allCases
            let choice = try ChoiceValidator().validate(input,maxRange: gameMode.count)
            let mode = gameMode[choice - 1]
            game.mode = mode
        } catch {
            view?.showMessage("Error Occured: \(error.localizedDescription)\n Restart the game")
            quit()
        }
    }
    
    func didReceivedMenuChoice(_ input: String) {
        do {
            let menu = Menu.allCases
            let choice = try ChoiceValidator().validate(input, maxRange: menu.count)
            userMenuChoice = menu[choice-1]
            
        } catch {
            view?.showMessage("Error Occured: \(error.localizedDescription)\n Restart the game")
            quit()
        }
    }

    func didReceivedPlayerCount(_ input: String) {
        do {
            let count = try CountValidator().validate(input, maxRange: 4)
            for ind in 0..<count {
                let id = PlayerId.allCases[ind]
                view?.readPlayerName(id: id)
            }
        } catch {
            view?.showMessage("Error Occured: \(error.localizedDescription)\n Restart the game")
            quit()
        }
    }
    
    func didReceivedPlayerName(for id: PlayerId, playerName: String) {
        do{
            let name = try NameValidator().validate(playerName)
            game.addPlayer(Player(id: id, name: name))
        } catch {
            view?.showMessage("Error Occured: \(error.localizedDescription)\n Restart the game")
            quit()
        }
        
    }
    func didRequestToQuit() {
        view?.readToSaveGame()
    }
    
    func didReceviedToSaveGame() {
        saveGame()
    }
    
    func didReceivedToNotSaveGame() {
        let semaphore = DispatchSemaphore(value: 0)
        Task {
            await deleteGameUseCase.execute()
            semaphore.signal()
        }
        semaphore.wait()
        view?.showMessage("---Game Not Saved---")
        quit()
    }
    
    func didRequestToRollDice() {
        //
    }
    
}

extension SnakeAndLadderPresenter: GameOutput {
    func showResultOfPlayerTurn(resultSet: ResultSet) {
        view?.showMessage("\(resultSet.playerInfo) rolled \(Symbol.dice) \(resultSet.diceRolledValue)")
        var message = "\(resultSet.playerInfo) \(resultSet.moveResult.state.message)"
        if let to = resultSet.moveResult.toPosition {
            message = message + " from \(resultSet.from) to \(to)"
        }
        view?.showMessage(message)

    }
}

