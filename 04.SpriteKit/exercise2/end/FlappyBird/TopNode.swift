//
//  TopNode.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 24.11.26.
//

import SpriteKit

final class TopNode: SKNode {
    init(width: CGFloat) {
        super.init()

        name = NodeName.sceneBorder

        physicsBody = SKPhysicsBody(
            rectangleOf: CGSize(
                width: width,
                height: 1
            )
        )
        physicsBody?.categoryBitMask = Physics.CategoryBitMask.environment
        physicsBody?.collisionBitMask = Physics.CollisionBitMask.environment
        physicsBody?.contactTestBitMask = Physics.ContactTestBitMask.environment
        physicsBody?.isDynamic = false
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
