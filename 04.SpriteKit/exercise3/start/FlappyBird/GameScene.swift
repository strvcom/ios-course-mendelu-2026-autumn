//
//  GameScene.swift
//  FlappyBird
//
//  Created by Róbert Oravec on 24.11.26.
//

import SpriteKit
import GameplayKit
import AVFoundation

final class GameScene: SKScene {
    var playerNode: PlayerNode?
    var baseNode: BaseNode?
    var score = 0
    var pointSound: SKAction?
    var hitSound: SKAction?
    var getReadyNode: SKSpriteNode?

    lazy var stateMachine = GameStateMachine(scene: self)

    var pipes: [PipeNode] {
        children.compactMap { $0 as? PipeNode }
    }

    override func didMove(to view: SKView) {
        super.didMove(to: view)

        physicsWorld.contactDelegate = self
        isPaused = true

        let backgroundNode = BackgroundNode()
        backgroundNode.anchorPoint = .zero
        addChild(backgroundNode)

        let baseNode = BaseNode()
        self.baseNode = baseNode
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

        let getReadyNode = SKSpriteNode(imageNamed: Assets.Textures.getReady)
        self.getReadyNode = getReadyNode
        getReadyNode.zPosition = Layer.ui
        // The empty spot in the image (where its bird used to be) sits
        // ~19 % of the image height below its centre; align it with the player.
        getReadyNode.position = CGPoint(
            x: size.width * 0.5,
            y: size.height * 0.5 + getReadyNode.size.height * 0.19
        )
        addChild(getReadyNode)

        try? AVAudioSession.sharedInstance().setCategory(.playback)
        try? AVAudioSession.sharedInstance().setActive(true)

        pointSound = SKAction.playSoundFileNamed(
            Assets.Sounds.point,
            waitForCompletion: false
        )
        hitSound = SKAction.playSoundFileNamed(
            Assets.Sounds.hit,
            waitForCompletion: false
        )

        stateMachine.enter(InitialState.self)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)

        switch stateMachine.currentState {
        case is InitialState:
            startGame()
        case is RunningState:
            playerNode?.flapWings()
        default:
            break
        }
    }

    private func spawnPipe() {
        let spaceBetweenPipes = (playerNode?.size.height ?? .zero) * 4

        let lastPipePosition = pipes.last?.position.y ?? size.height * 0.5

        let randomOffset = CGFloat.random(in: -150 ... 150)

        let topYOffsetTreshold = size.height - spaceBetweenPipes * 0.5

        let bottomYOffsetTrehsold = (baseNode?.position.y ?? .zero)
            + (baseNode?.size.height ?? .zero)
            + spaceBetweenPipes * 0.5

        let pipeYPosition: CGFloat = {
            let pipeYPosition = lastPipePosition + randomOffset

            if pipeYPosition > topYOffsetTreshold || pipeYPosition < bottomYOffsetTrehsold {
                return lastPipePosition - randomOffset
            } else {
                return pipeYPosition
            }
        }()

        let pipeNode = PipeNode(spaceBetweenPipes: spaceBetweenPipes)
        pipeNode.position = CGPoint(
            x: size.width + pipeNode.width * 0.5,
            y: pipeYPosition
        )

        addChild(pipeNode)

        let moveAction = SKAction.move(
            to: CGPoint(
                x: -pipeNode.width * 0.5,
                y: pipeYPosition
            ),
            duration: 5
        )

        pipeNode.run(
            .group([
                .sequence([
                    moveAction,
                    .removeFromParent()
                ]),
                .sequence([
                    .wait(forDuration: 2.5),
                    .run { [weak self] in
                        self?.spawnPipe()
                    }
                ])
            ])
        )
    }

    private func startGame() {
        isPaused = false

        getReadyNode?.isHidden = true

        spawnPipe()

        stateMachine.enter(RunningState.self)
    }

    private func endGame() {
        stateMachine.enter(FinishedState.self)

        pipes.forEach { $0.removeAllActions() }

        if let hitSound {
            run(hitSound)
        }
    }

    private func increaseScore(node: SKNode?) {
        guard let pipeNode = node?.parent as? PipeNode else {
            return
        }

        score += 1

        pipeNode.removeSpaceBetweenPipes()

        if let pointSound {
            run(pointSound)
        }
    }
}

extension GameScene: SKPhysicsContactDelegate {
    func didBegin(_ contact: SKPhysicsContact) {
        guard stateMachine.currentState is RunningState else {
            return
        }

        let noPlayerContactBody = if contact.bodyA.node?.name == NodeName.player {
            contact.bodyB
        } else {
            contact.bodyA
        }

        switch noPlayerContactBody.node?.name {
        case NodeName.pipe, NodeName.base, NodeName.sceneBorder:
            endGame()
        case NodeName.spaceBeetweenPipes:
            increaseScore(node: noPlayerContactBody.node)
        default:
            break
        }
    }
}
