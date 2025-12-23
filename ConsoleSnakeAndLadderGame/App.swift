//
//  App.swift
//  ConsoleSnakeAndLadderGame
//
//  Created by Esakkinathan B on 23/12/25.
//

@main
struct App {
    
    static func main() async {
        
        let snakes  = [19 : 4, 13 : 7, 48 : 14, 57 : 36, 68 : 49, 83 : 61, 87 : 66, 94 : 88, 98 : 84]
        let ladders = [6 : 24, 10 : 12, 20 : 38, 11 : 33, 40 : 59, 45 : 54, 72 : 91, 64 : 78, 86 : 96]

        var items: [Int: BoardItem] = [:]

        func createItem(objects:[Int:Int], _ function: (_ start: Int,_ end: Int) -> BoardItem){
            for (start, end) in objects{
                items[start] = function(start, end)
            }
        }

        createItem(objects: snakes){ start, end in
            Snake(start: start, end: end)
        }
        createItem(objects: ladders){ start, end in
            Ladder(start: start, end: end)
        }

        let board = Board(items: items)
        let game = Game(board: board)
        let dataStorage: DataStorage = GameDataStorage()
        let dataManager: DataManager = GameDataManager(dataStorage: dataStorage)

        let addGameUseCase: AddGameUseCase = AddGameData(manager: dataManager)
        let deleteGameUseCase: DeleteGameUseCase = DeleteGameData(manager: dataManager)
        let loadGameUseCase: LoadGameUseCase = LoadGameData(manager: dataManager)

        let presenter = SnakeAndLadderPresenter(game: game, addGameUseCase: addGameUseCase,deleteGameUseCase: deleteGameUseCase, loadGameUseCase: loadGameUseCase)

        let view = View(presenter: presenter)

        presenter.view = view
        game.presenter = presenter

        await presenter.run()
        
    }
}
