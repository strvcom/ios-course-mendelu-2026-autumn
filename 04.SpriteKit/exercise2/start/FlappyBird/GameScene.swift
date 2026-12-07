//
//  GameScene.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 24.11.26.
//

import SpriteKit

final class GameScene: SKScene {
    var playerNode: PlayerNode?

    override func didMove(to view: SKView) {
        super.didMove(to: view)

        let backgroundNode = BackgroundNode()
        backgroundNode.anchorPoint = .zero
        addChild(backgroundNode)

        let baseNode = BaseNode()
        baseNode.anchorPoint = .zero
        baseNode.position = CGPoint(
            x: 0,
            y: -baseNode.size.height * 0.3
        )
        addChild(baseNode)

        let playerNode = PlayerNode()
        self.playerNode = playerNode
        playerNode.position = CGPoint(
            x: backgroundNode.size.width * 0.5,
            y: backgroundNode.size.height * 0.5
        )
        addChild(playerNode)

        let topNode = TopNode(width: size.width)
        topNode.position = CGPoint(
            x: size.width * 0.5,
            y: size.height
        )
        addChild(topNode)

        let leftNode = SideNode(height: size.height)
        leftNode.position = CGPoint(
            x: 0,
            y: size.height * 0.5
        )
        addChild(leftNode)

        let rightNode = SideNode(height: size.height)
        rightNode.position = CGPoint(
            x: size.width,
            y: size.height * 0.5
        )
        addChild(rightNode)

        let pipe = PipeNode(spaceBetweenPipes: 40)
        pipe.position = CGPoint(
            x: size.width * 0.5,
            y: size.height * 0.5
        )
        addChild(pipe)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)

        playerNode?.flapWings()
    }
}
