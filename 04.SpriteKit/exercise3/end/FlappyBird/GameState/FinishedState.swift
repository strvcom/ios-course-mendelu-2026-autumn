//
//  FinishedState.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 07.12.26.
//

import GameplayKit

final class FinishedState: GKState {
    private weak var scene: GameScene?

    private(set) var score = 0

    init(scene: GameScene) {
        self.scene = scene

        super.init()
    }

    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass is InitialState.Type
    }

    override func didEnter(from previousState: GKState?) {
        super.didEnter(from: previousState)

        score = stateMachine?.state(forClass: RunningState.self)?.score ?? 0

        guard let scene else {
            return
        }

        scene.pipes.forEach { $0.removeAllActions() }

        if let hitSound = scene.hitSound {
            scene.run(hitSound)
        }

        scene.scoreNode?.setScore(score)
        scene.restartButtonNode?.isHidden = false
    }
}
