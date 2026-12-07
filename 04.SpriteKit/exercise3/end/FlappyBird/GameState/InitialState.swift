//
//  InitialState.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 07.12.26.
//

import GameplayKit

final class InitialState: GKState {
    private weak var scene: GameScene?

    init(scene: GameScene) {
        self.scene = scene

        super.init()
    }

    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass is RunningState.Type
    }

    override func didEnter(from previousState: GKState?) {
        super.didEnter(from: previousState)

        guard let scene else {
            return
        }

        scene.pipes.forEach { $0.removeFromParent() }

        scene.resetPlayer()

        scene.scoreNode?.setScore(0)
        scene.scoreNode?.isHidden = true
        scene.getReadyNode?.isHidden = false
        scene.restartButtonNode?.isHidden = true
    }
}
