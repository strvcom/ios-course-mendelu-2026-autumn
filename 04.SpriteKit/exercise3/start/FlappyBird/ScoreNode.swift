//
//  ScoreNode.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 07.12.26.
//

import SpriteKit

final class ScoreNode: SKLabelNode {
    override init() {
        super.init()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setScore(_ score: Int) {
    }
}
