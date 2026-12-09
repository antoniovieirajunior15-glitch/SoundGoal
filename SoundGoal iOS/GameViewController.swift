//
//  GameViewController.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 13/11/26.
//

import UIKit
import SpriteKit

class GameViewController: UIViewController {

    override func loadView() {
        self.view = SKView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let skView = self.view as! SKView
        skView.ignoresSiblingOrder = true
        skView.showsFPS = true      
        skView.showsNodeCount = true
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let skView = self.view as! SKView
        guard skView.scene == nil, skView.bounds.size != .zero else { return }

        let menuScene = MenuScene(size: skView.bounds.size)
        menuScene.scaleMode = .aspectFill
        skView.presentScene(menuScene)
    }

    // O jogo só funciona deitado: sempre na horizontal, desde a abertura
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .landscape
    }
    
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        .landscapeRight
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
}
