//
//  RunningState.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 07.12.26.
//

import GameplayKit

final class RunningState: GKState {
    private weak var scene: GameScene?

    private(set) var score = 0

    init(scene: GameScene) {
        self.scene = scene

        super.init()
    }

    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass is FinishedState.Type
    }

    override func didEnter(from previousState: GKState?) {
        super.didEnter(from: previousState)

        score = 0

        guard let scene else {
            return
        }

        scene.playerNode?.physicsBody?.affectedByGravity = true

        scene.getReadyNode?.isHidden = true
        scene.scoreNode?.setScore(score)
        scene.scoreNode?.isHidden = false

        scene.spawnPipe()
    }

    func increaseScore() {
        score += 1

        scene?.scoreNode?.setScore(score)
    }
}
