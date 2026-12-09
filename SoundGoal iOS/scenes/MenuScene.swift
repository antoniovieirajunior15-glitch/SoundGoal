//
//  MenuScene.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 13/11/26.
//
import Foundation
import SpriteKit

class MenuScene: SKScene {
    var background: SKSpriteNode
    var logo: SKSpriteNode
    
    var playButton: SKSpriteNode
    
    var optionsButton: SKSpriteNode
    var soundButton: SKSpriteNode

    override init(size: CGSize) {
    
        var realSize = size
        if realSize.width / realSize.height <= 1 {
            realSize = CGSize(width: 852, height: 393)
        }
        
        background = SKSpriteNode(imageNamed: "backgro")
        background.scale(to: realSize)
        background.position = CGPoint(x: realSize.width/2, y: realSize.height/2)
        background.zPosition = -1
        background.alpha = 0.7
        background.name = "background"
        
        // Logo do jogo no topo (imagem com proporção 3:1)
        logo = SKSpriteNode(imageNamed: "logo")
        logo.scale(to: CGSize(width: 570, height: 190))
        logo.position = CGPoint(x: realSize.width/2, y: realSize.height * 0.64)
        logo.zPosition = 2
        
        // Botão Start abaixo da logo, mantendo a proporção da imagem (294x114)
        playButton = SKSpriteNode(imageNamed: "playButton")
        playButton.scale(to: CGSize(width: 260, height: 260 * 114 / 294))
        playButton.position = CGPoint(x: realSize.width/2, y: realSize.height * 0.2)
        playButton.zPosition = 0
        playButton.name = "playButton"

        optionsButton = SKSpriteNode(imageNamed: "optionsbutton")
        optionsButton.scale(to: CGSize(width: 100, height: 100))
        optionsButton.position = CGPoint(x: realSize.width - 80, y: realSize.height - 60)
        optionsButton.zPosition = 0
        optionsButton.name = "optionsButton"

        soundButton = SKSpriteNode(imageNamed: "soundButton")
        if !SoundManager.shared.soundEnabled {
            soundButton.texture = SKTexture(imageNamed: "soundButtonOFF")
        }
        soundButton.scale(to: CGSize(width: 100, height: 100))
        soundButton.position = CGPoint(x: 80, y: realSize.height - 60)
        soundButton.zPosition = 0
        soundButton.name = "soundButton"

        super.init(size: realSize)
        
        SoundManager.soundTrack.playSoundtrack()
        addChild(background)
        addChild(soundButton)
        addChild(playButton)
        addChild(optionsButton)
        addChild(logo)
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
                // O botão de som toca o clique só depois de ligar/desligar (ver abaixo)
                if name.contains("Button") && name != "soundButton" {
                    vibrate(with: .light)
                    SoundManager.shared.playButtonSound()
                }
                if name.contains("Toggle") {
                    vibrate(with: .light)
                    SoundManager.shared.playToggleSound()
                }
                
                switch name {
                case "playButton":
                    let tutorialScene = TutorialScene(size: self.size)
                    tutorialScene.scaleMode = self.scaleMode
                    animateButton(button: playButton)
                    transitionToNextScene(scene: tutorialScene)
                case "optionsButton":
                    let optionsScene = OptionsScene(size: self.size)
                    optionsScene.scaleMode = self.scaleMode
                    animateButton(button: optionsButton)
                    transitionToNextScene(scene: optionsScene)
                case "soundButton":
                    vibrate(with: .light)
                    SoundManager.shared.changeSound()
                    // Só faz o clique ao ligar o som; ao desligar fica em silêncio
                    if SoundManager.shared.soundEnabled {
                        SoundManager.shared.playButtonSound()
                    }
                    animateSoundButton(button: soundButton, isOn: SoundManager.shared.soundEnabled)
                    SoundManager.soundTrack.playSoundtrack()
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
