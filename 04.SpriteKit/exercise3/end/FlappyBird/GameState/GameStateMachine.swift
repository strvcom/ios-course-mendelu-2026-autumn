//
//  GameStateMachine.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 07.12.26.
//

import GameplayKit

final class GameStateMachine: GKStateMachine {
    var initialState: InitialState? {
        state(forClass: InitialState.self)
    }

    var runningState: RunningState? {
        state(forClass: RunningState.self)
    }

    var finishedState: FinishedState? {
        state(forClass: FinishedState.self)
    }

    init(scene: GameScene) {
        super.init(
            states: [
                InitialState(scene: scene),
                RunningState(scene: scene),
                FinishedState(scene: scene)
            ]
        )
    }
}
