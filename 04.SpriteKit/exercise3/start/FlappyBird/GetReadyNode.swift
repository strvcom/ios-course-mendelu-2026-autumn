//
//  GetReadyNode.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 07.12.26.
//

import SpriteKit

final class GetReadyNode: SKSpriteNode {
    init() {
        let texture = SKTexture(imageNamed: Assets.Textures.getReady)

        super.init(
            texture: texture,
            color: .clear,
            size: texture.size()
        )

        zPosition = Layer.ui
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
