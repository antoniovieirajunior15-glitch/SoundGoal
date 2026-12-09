//
//  Utils.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 02/12/26.
//

import Foundation
import SpriteKit

let appFont = "Retro Gaming"
let waitForAnimation = SKAction.wait(forDuration: 0.2)
let fadeOut = SKAction.fadeOut(withDuration: 0.4)

func animateButton(button: SKSpriteNode) {
    button.texture = SKTexture(imageNamed: String((button.name ?? "") + "Pressed"))
}
func deactivateButton(button: SKSpriteNode) {
    button.texture = SKTexture(imageNamed: button.name ?? "")
}

func animateToggle(toggle: SKSpriteNode, isOn: Bool) {
    toggle.texture = SKTexture(imageNamed: "toggleTranslation")
    toggle.run(waitForAnimation) {
        if(isOn) {
            toggle.texture = SKTexture(imageNamed: "toggleOn")
        } else {
            toggle.texture = SKTexture(imageNamed: "toggleOff")
        }
        
    }
    
}

func animateSoundButton(button: SKSpriteNode, isOn: Bool) {
    let displaySize = button.frame.size
    setTexture(SKTexture(imageNamed: "soundButtonPressed"), on: button, size: displaySize)
    button.run(waitForAnimation) {
        let textureName = isOn ? "soundButton" : "soundButtonOFF"
        setTexture(SKTexture(imageNamed: textureName), on: button, size: displaySize)
    }
}

// Troca a textura mantendo o botão com o mesmo tamanho na tela.
func setTexture(_ texture: SKTexture, on button: SKSpriteNode, size: CGSize) {
    button.texture = texture
    button.xScale = 1
    button.yScale = 1
    button.size = size
}
