//
//  DeleteGameUseCase.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 22/12/25.
//
import Dispatch

protocol DeleteGameUseCase {
    var manager: DataManager { get }
    func execute() async
}

class DeleteGameData: DeleteGameUseCase {
    var manager: DataManager
    init(manager: DataManager) {
        self.manager = manager
    }
    
    func execute() async {
        await manager.delete()
        
    }
}

