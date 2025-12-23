//
//  LoadGameUseCase.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 22/12/25.
//
import Dispatch

protocol LoadGameUseCase{
    var manager: DataManager { get }
    func execute() async -> (SnakeAndLadderPresenter) -> Void
}

class LoadGameData: LoadGameUseCase {
    var manager: DataManager
    init(manager: DataManager) {
        self.manager = manager
    }
    
    func execute() async -> (SnakeAndLadderPresenter) -> Void {
        let gameData = await manager.load()
        return { presenter in
            if let data = gameData {
                presenter.game.mode = data.mode
                data.players.forEach { presenter.game.addPlayer($0) }
                presenter.game.setPlayerIndex(data.playerIndex)
            } else {
                presenter.view?.showMessage("No previous Game found..! Restart a New Game")
                presenter.quit()
            }
        }
    }
}


