//
//  RunningState.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 07.12.26.
//

import GameplayKit

final class RunningState: GKState {
    private weak var scene: GameScene?

    init(scene: GameScene) {
        self.scene = scene

        super.init()
    }
}
