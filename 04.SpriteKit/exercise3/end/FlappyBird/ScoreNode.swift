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

        zPosition = Layer.ui

        setScore(0)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setScore(_ score: Int) {
        attributedText = NSAttributedString(
            string: "\(score)",
            attributes: [
                NSAttributedString.Key.strokeColor: UIColor.black,
                NSAttributedString.Key.foregroundColor: UIColor.white,
                NSAttributedString.Key.strokeWidth: -2.0,
                NSAttributedString.Key.font: UIFont(
                    name: Assets.Fonts.flappy,
                    size: 48
                ) as Any
            ]
        )
    }
}
