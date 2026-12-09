//
//  OptionsScene.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 27/11/26.
//

import Foundation
import SpriteKit

class OptionsScene: SKScene {
    var background: SKSpriteNode
    var titleLabel: SKLabelNode
    var backButton: SKSpriteNode
    var soundToggle: SKSpriteNode
    var vibrationToggle: SKSpriteNode
    var soundLabel: SKLabelNode
    var vibrationLabel: SKLabelNode
    
    override init(size: CGSize) {
        background = SKSpriteNode(imageNamed: "backgro")
        background.scale(to: size)
        background.position = CGPoint(x: size.width/2, y: size.height/2)
        background.zPosition = -1
        background.name = "background"
        background.alpha = 0.7
        
        titleLabel = SKLabelNode(text: "Options")
        titleLabel.fontSize = 56
        titleLabel.fontName = appFont
        titleLabel.fontColor = .white
        titleLabel.position = CGPoint(x: size.width/2, y: size.height/1.3)
        titleLabel.zPosition = 2        
        backButton = SKSpriteNode(imageNamed: "BackButton")
        backButton.scale(to: CGSize(width: 100, height: 100))
        backButton.position = CGPoint(x: 80, y: size.height - 60)
        backButton.zPosition = 0
        backButton.name = "BackButton"
        
        soundLabel = SKLabelNode(text: "Sound")
        soundLabel.fontSize = 24
        soundLabel.fontName = "Retro Gaming"
        soundLabel.fontColor = .white
        soundLabel.position = CGPoint(x: titleLabel.position.x, y: titleLabel.position.y - 100)
        soundLabel.zPosition = 0
        
        soundToggle = SKSpriteNode(imageNamed: "toggleOn")
        if(!SoundManager.shared.soundEnabled) {
            soundToggle.texture = SKTexture(imageNamed: "toggleOff")
        }
        soundToggle.scale(to: CGSize(width: 120, height: 60))
        soundToggle.position = CGPoint(x: soundLabel.position.x, y: soundLabel.position.y - 40)
        soundToggle.zPosition = 0
        soundToggle.name = "soundToggle"
        
        vibrationLabel = SKLabelNode(text: "Vibration")
        vibrationLabel.fontSize = 24
        vibrationLabel.zPosition = 0
        vibrationLabel.fontName = "Retro Gaming"
        vibrationLabel.fontColor = .white
        vibrationLabel.position = CGPoint(x: soundToggle.position.x, y: soundToggle.position.y - 70)

        vibrationToggle = SKSpriteNode(imageNamed: "toggleOn")
        if(!UserConfig.shared.vibration) {
            vibrationToggle.texture = SKTexture(imageNamed: "toggleOff")
        }
        vibrationToggle.scale(to: CGSize(width: 120, height: 60))
        vibrationToggle.position = CGPoint(x: vibrationLabel.position.x, y: vibrationLabel.position.y - 40)
        vibrationToggle.zPosition = 0
        vibrationToggle.name = "vibrationToggle"
        
        super.init(size: size)
        addChild(background)
        addChild(backButton)
        addChild(vibrationLabel)
        addChild(soundLabel)
        addChild(soundToggle)
        addChild(vibrationToggle)
        addChild(titleLabel)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: self)
            let touchedNode = atPoint(location)
            if let name = touchedNode.name {
                if(name.contains("Button") ) {
                    vibrate(with: .light)
                    SoundManager.shared.playButtonSound()
                }
                if(name.contains("Toggle")) {
                    vibrate(with: .light)
                    if name != "soundToggle" {
                        SoundManager.shared.playToggleSound()
                    }
                }
                switch name {
                case "BackButton":
                    let menuScene = MenuScene(size: self.size)
                    menuScene.scaleMode = self.scaleMode
                    animateButton(button: backButton)
                    transitionToNextScene(scene: menuScene)
                case "soundToggle":
                    SoundManager.soundTrack.changeSound()
                    animateToggle(toggle: soundToggle, isOn: SoundManager.shared.soundEnabled)
                    // Só faz o clique ao ligar o som; ao desligar fica em silêncio
                    if(SoundManager.soundTrack.soundEnabled) {
                        SoundManager.shared.playToggleSound()
                        SoundManager.soundTrack.playSoundtrack()
                    }
                    break
                case "vibrationToggle":
                    UserConfig.shared.changeVibration()
                    animateToggle(toggle: vibrationToggle, isOn: UserConfig.shared.vibration)
                    break
                default:
                    break
                }
            }
        }
    }
    
    override func update(_ currentTime: TimeInterval) {
        
    }
    func transitionToNextScene(scene: SKScene) {
        self.run(waitForAnimation) {
            self.view?.presentScene(scene)
        }
    }
}
