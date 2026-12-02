//
//  GameViewController.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 13/11/26.
//

import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        

        // Present the scene
        let menuScene = MenuScene(size: view.bounds.size)
            menuScene.scaleMode = .aspectFill
            let skView = self.view as! SKView
            
            skView.presentScene(menuScene)
            
        }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .phone {
            return .allButUpsideDown
        } else {
            return .all
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}
