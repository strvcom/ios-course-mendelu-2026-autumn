//
//  PlayerNode.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 24.11.26.
//

import SpriteKit

final class PlayerNode: SKSpriteNode {
    private var wingSound: SKAction?

    init() {
        let textureAtlas = SKTextureAtlas(named: Assets.Textures.bird)

        let textures = textureAtlas
            .textureNames
            .sorted()
            .map { textureAtlas.textureNamed($0) }

        super.init(
            texture: textures.first,
            color: .clear,
            size: textures.first?.size() ?? .zero
        )

        zPosition = Layer.player

        let animateAction = SKAction.animate(
            with: textures,
            timePerFrame: 0.2,
            resize: false,
            restore: true
        )

        let animateForeverAction = SKAction.repeatForever(animateAction)

        run(animateForeverAction)

        name = NodeName.player

        physicsBody = SKPhysicsBody(
            texture: textures.first ?? SKTexture(),
            size: textures.first?.size() ?? .zero
        )
        physicsBody?.categoryBitMask = Physics.CategoryBitMask.player
        physicsBody?.collisionBitMask = Physics.CollisionBitMask.player
        physicsBody?.contactTestBitMask = Physics.ContactTestBitMask.player

        wingSound = SKAction.playSoundFileNamed(
            Assets.Sounds.wing,
            waitForCompletion: false
        )
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func flapWings() {
        if let wingSound {
            run(wingSound)
        }

        physicsBody?.velocity = .zero

        physicsBody?.applyImpulse(
            CGVector(
                dx: 0,
                dy: size.height * 0.4
            )
        )
    }
}
