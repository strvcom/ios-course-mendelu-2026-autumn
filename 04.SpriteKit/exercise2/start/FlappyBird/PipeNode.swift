//
//  PipeNode.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 01.12.26.
//

import SpriteKit

final class PipeNode: SKNode {
    private let spaceBetweenPipes: CGFloat

    let width: CGFloat

    init(spaceBetweenPipes: CGFloat) {
        self.spaceBetweenPipes = spaceBetweenPipes

        let pipeTexture = SKTexture(imageNamed: Assets.Textures.pipe)

        let pipeTextureSize = pipeTexture.size()

        self.width = pipeTextureSize.width

        super.init()

        createUpPipe(texture: pipeTexture)
        createDownPipe(texture: pipeTexture)

        zPosition = Layer.pipe
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func createPipe(texture: SKTexture) -> SKSpriteNode {
        let pipe = SKSpriteNode(texture: texture)
        pipe.name = NodeName.pipe
        pipe.physicsBody = SKPhysicsBody(
            texture: texture,
            size: texture.size()
        )
        pipe.physicsBody?.categoryBitMask = Physics.CategoryBitMask.environment
        pipe.physicsBody?.collisionBitMask = Physics.CollisionBitMask.environment
        pipe.physicsBody?.contactTestBitMask = Physics.ContactTestBitMask.environment
        pipe.physicsBody?.isDynamic = false
        return pipe
    }

    private func createUpPipe(texture: SKTexture) {
        let pipe = createPipe(texture: texture)
        pipe.zRotation = .pi
        pipe.position = CGPoint(
            x: 0,
            y: pipe.size.height * 0.5 + spaceBetweenPipes * 0.5
        )
        addChild(pipe)
    }

    private func createDownPipe(texture: SKTexture) {
        let pipe = createPipe(texture: texture)
        pipe.position = CGPoint(
            x: 0,
            y: -pipe.size.height * 0.5 - spaceBetweenPipes * 0.5
        )
    }
}
