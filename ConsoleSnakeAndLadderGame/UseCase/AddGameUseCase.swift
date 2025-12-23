//
//  AddGameUseCase.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 22/12/25.
//
import Dispatch
protocol AddGameUseCase {
    var manager: DataManager { get }
    func execute(request: GameData) async -> (SnakeAndLadderPresenter) -> Void
}

class AddGameData: AddGameUseCase {
    var manager: DataManager
    init(manager: DataManager) {
        self.manager = manager
    }
    func execute(request: GameData) async -> (SnakeAndLadderPresenter) -> Void{
        await manager.add(gameData: request)
        return { presenter in
            presenter.view?.showMessage("---Game Saved---")
        }
    }
}
