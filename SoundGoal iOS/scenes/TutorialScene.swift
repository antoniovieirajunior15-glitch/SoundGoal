//
//  TutorialScene.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 02/12/26.
//

import Foundation
import SpriteKit

class TutorialScene: SKScene {
    var background: SKSpriteNode
    var player: SKSpriteNode
    var legenda: SKSpriteNode
    var legendaLabel: SKLabelNode
    var nextButton: SKSpriteNode
    
    // Textos exibidos na legenda, em ordem. Cada toque no botão avança para o próximo.
    let legendas = [
        "Legenda 1",
        "Legenda 2",
        "Legenda 3"
    ]
    var legendaIndex = 0
    
    override init(size: CGSize) {
        background = SKSpriteNode(imageNamed: "menuBackground")
        background.scale(to: size)
        background.position = CGPoint(x: size.width/2, y: size.height/2)
        background.zPosition = -1
        background.alpha = 0.7
        background.name = "background"
        
        // Painel ocupa toda a largura da parte de baixo da tela.
        // centerRect mantém a borda do painel sem distorcer ao esticar a imagem.
        legenda = SKSpriteNode(imageNamed: "legenda")
        legenda.centerRect = CGRect(x: 0.1, y: 0.2, width: 0.8, height: 0.6)
        legenda.scale(to: CGSize(width: size.width - 16, height: 115))
        legenda.position = CGPoint(x: size.width/2, y: 62)
        legenda.zPosition = 2
        legenda.name = "legenda"
        
        // Player à esquerda, com a parte de baixo escondida atrás do painel.
        player = SKSpriteNode(imageNamed: "player")
        player.scale(to: CGSize(width: 200, height: 300))
        player.position = CGPoint(x: 160, y: 198)
        player.zPosition = 1
        player.name = "player"
        
        legendaLabel = SKLabelNode(text: legendas.first)
        legendaLabel.fontName = appFont
        legendaLabel.fontSize = 18
        legendaLabel.fontColor = .white
        legendaLabel.numberOfLines = 0
        legendaLabel.preferredMaxLayoutWidth = size.width - 120
        legendaLabel.horizontalAlignmentMode = .left
        legendaLabel.verticalAlignmentMode = .center
        legendaLabel.position = CGPoint(x: 36, y: legenda.position.y)
        legendaLabel.zPosition = 3
        
        // Botão no canto inferior direito do painel
        nextButton = SKSpriteNode(imageNamed: "buttonpassion")
        nextButton.scale(to: CGSize(width: 40, height: 40))
        nextButton.position = CGPoint(x: size.width - 42, y: 34)
        nextButton.zPosition = 3
        nextButton.name = "nextButton"
        
        super.init(size: size)
        addChild(background)
        addChild(player)
        addChild(legenda)
        addChild(legendaLabel)
        addChild(nextButton)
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
                if name.contains("Button") {
                    vibrate(with: .light)
                    SoundManager.shared.playButtonSound()
                }
                switch name {
                case "nextButton":
                    animateNextButton()
                    showNextLegenda()
                default:
                    break
                }
            }
        }
    }
    
    override func update(_ currentTime: TimeInterval) {
        
    }
    
    // Mostra a textura pressionada e volta para a normal após a animação.
    func animateNextButton() {
        let displaySize = nextButton.frame.size
        setTexture(SKTexture(imageNamed: "buttonpassionPress"), on: nextButton, size: displaySize)
        nextButton.run(waitForAnimation) {
            setTexture(SKTexture(imageNamed: "buttonpassion"), on: self.nextButton, size: displaySize)
        }
    }
    
    func showNextLegenda() {
        guard legendaIndex < legendas.count - 1 else { return }
        legendaIndex += 1
        legendaLabel.text = legendas[legendaIndex]
    }
    
    func transitionToNextScene(scene: SKScene) {
        self.run(waitForAnimation) {
            self.view?.presentScene(scene)
        }
    }
}
