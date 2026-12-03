//
//  GameScene.swift
//  SoundGoal Shared
//
//  Created by Antonio Gilvan Costa Vieira Junior on 13/11/26.
//

import SpriteKit
import GameplayKit

class GameScene: SKScene {
    var background: SKSpriteNode
    var goleiro: SKSpriteNode
    var overlay: SKSpriteNode
    
    // Cards que explicam o jogo, mostrados um por vez a cada toque na tela
    let cardNames = ["card1", "card2", "card3"]
    var cards: [SKSpriteNode] = []
    var cardsDone = false
    
    override init(size: CGSize) {
        background = SKSpriteNode(imageNamed: "menuBackground")
        background.scale(to: size)
        background.position = CGPoint(x: size.width/2, y: size.height/2)
        background.zPosition = -1
        background.alpha = 0.7
        background.name = "background"
        
        // Goleiro em frente ao gol. Posição e tamanho são proporcionais ao fundo
        // (a imagem do fundo tem 874x401 e o goleiro fica centralizado na pequena área).
        goleiro = SKSpriteNode(imageNamed: "goleiro1")
        let goleiroHeight = 116 * size.height / 401
        goleiro.scale(to: CGSize(width: goleiroHeight * 382 / 366, height: goleiroHeight))
        goleiro.position = CGPoint(x: size.width * 0.509, y: size.height * 0.514)
        goleiro.zPosition = 1
        goleiro.name = "goleiro"
        
        // Escurece o fundo enquanto os cards estão na tela
        overlay = SKSpriteNode(color: .black, size: size)
        overlay.position = CGPoint(x: size.width/2, y: size.height/2)
        overlay.zPosition = 5
        overlay.alpha = 0
        
        super.init(size: size)
        addChild(background)
        addChild(goleiro)
        addChild(overlay)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        // O primeiro card entra sozinho; os próximos entram a cada toque
        run(SKAction.wait(forDuration: 0.5)) { [weak self] in
            self?.showNextCard()
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !cardsDone else { return }
        // Evita pular cards enquanto ainda estão animando
        guard cards.allSatisfy({ !$0.hasActions() }) else { return }
        
        vibrate(with: .light)
        SoundManager.shared.playButtonSound()
        
        if cards.count < cardNames.count {
            showNextCard()
        } else {
            hideCards()
        }
    }
    
    override func update(_ currentTime: TimeInterval) {
        
    }
    
    // Cards ficam lado a lado; cada um sobe de baixo da tela com um "pop".
    func showNextCard() {
        let index = cards.count
        guard index < cardNames.count else { return }
        
        if index == 0 {
            overlay.run(SKAction.fadeAlpha(to: 0.5, duration: 0.3))
        }
        
        let texture = SKTexture(imageNamed: cardNames[index])
        let card = SKSpriteNode(texture: texture)
        let cardHeight = size.height * 0.74
        let textureSize = texture.size()
        card.size = CGSize(width: cardHeight * textureSize.width / max(textureSize.height, 1), height: cardHeight)
        
        // Posições: 1/5, 1/2 e 4/5 da largura da tela
        let xPositions: [CGFloat] = [0.2, 0.5, 0.8]
        let finalPosition = CGPoint(x: size.width * xPositions[index], y: size.height/2)
        card.position = CGPoint(x: finalPosition.x, y: -cardHeight/2)
        card.zPosition = 10 + CGFloat(index)
        card.setScale(0.6)
        card.alpha = 0
        card.zRotation = 0.15
        addChild(card)
        cards.append(card)
        
        let move = SKAction.move(to: finalPosition, duration: 0.4)
        move.timingMode = .easeOut
        let entrada = SKAction.group([
            move,
            SKAction.fadeIn(withDuration: 0.25),
            SKAction.rotate(toAngle: 0, duration: 0.4),
            SKAction.sequence([
                SKAction.scale(to: 1.08, duration: 0.3),
                SKAction.scale(to: 1.0, duration: 0.1)
            ])
        ])
        card.run(entrada)
    }
    
    // Tira os cards da tela e libera o jogo
    func hideCards() {
        cardsDone = true
        for (i, card) in cards.enumerated() {
            let saida = SKAction.group([
                SKAction.moveBy(x: 0, y: size.height, duration: 0.35),
                SKAction.fadeOut(withDuration: 0.35)
            ])
            saida.timingMode = .easeIn
            card.run(SKAction.sequence([
                SKAction.wait(forDuration: Double(i) * 0.08),
                saida,
                SKAction.removeFromParent()
            ]))
        }
        cards.removeAll()
        overlay.run(SKAction.fadeOut(withDuration: 0.35)) { [weak self] in
            self?.startGame()
        }
    }
    
    func startGame() {
        // Lógica do jogo começa aqui
    }
}
