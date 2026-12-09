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
    

    let legendas = [
        "Hey! Ever imagined playing soccer without seeing the ball? Let me show you how!",
        "Our ball is different! It has bells inside that make noise when it moves.",
        "In this sport, not all athletes are 100% blind, but all outfield players wear blindfolds to ensure equal playing conditions.",
        "There are five of us on the field: four outfield players and one goalkeeper!",
        "The sound of the ball and our team's guidance help us find the way to the goal, telling us which direction to kick: left or right!",
        "Enough talk! Can you score a goal using only your hearing? Let's go!"
    ]
    var legendaIndex = 0
    let playerPorLegenda = [
        2: "player2",
        4: "player3",
        5: "player4"
    ]
    enum Ilustracao {
        case imagens([String])
        case versus(esquerda: String, direita: String)
    }
    
    let ilustracaoPorLegenda: [Int: [(trecho: String, ilustracao: Ilustracao)]] = [
        0: [("Ever imagined playing soccer without seeing the ball?", .imagens(["bola", "bolasem"]))],
        1: [("It has bells inside that make noise when it moves.", .imagens(["bolasom"]))],
        2: [
            ("In this sport, not all athletes are 100% blind,", .imagens(["playerexe"])),
            ("but all outfield players wear blindfolds to ensure equal playing conditions.", .imagens(["playerexemplo"]))
        ],
        3: [("There are five of us on the field", .versus(esquerda: "jogadores", direita: "jogadores2"))],
        4: [
            ("left", .imagens(["comissaor"])),
            ("right!", .imagens(["comissaoD"]))
        ]
    ]
    let pausaDepoisDoTrecho: [Int: [String: TimeInterval]] = [
        4: ["left": 1.5]
    ]
    
    var ilustracao: SKNode?
    var etapasDaFala: [(posicao: Int, ilustracao: Ilustracao)] = []
    var etapaMostrada = -1
    let typingSpeed: TimeInterval = 0.04
    var isTyping: Bool { legendaLabel.action(forKey: "typing") != nil }
    
    override init(size: CGSize) {
        background = SKSpriteNode(imageNamed: "menuBackground")
        background.scale(to: size)
        background.position = CGPoint(x: size.width/2, y: size.height/2)
        background.zPosition = -1
        background.alpha = 0.7
        background.name = "background"
        
        let legendaTexture = SKTexture(rect: CGRect(x: 0, y: 0.14, width: 1, height: 0.44),
                                       in: SKTexture(imageNamed: "legenda"))
        legenda = SKSpriteNode(texture: legendaTexture)
        legenda.size = CGSize(width: size.width - 16, height: 125)
        legenda.position = CGPoint(x: size.width/2, y: 70)
        legenda.zPosition = 2
        legenda.name = "legenda"
        

        player = SKSpriteNode(imageNamed: "player")
        player.scale(to: CGSize(width: 280, height: 420))
        player.position = CGPoint(x: 170, y: 145)
        player.zPosition = 1
        player.name = "player"
        

        legendaLabel = SKLabelNode(text: "")
        legendaLabel.fontName = appFont
        legendaLabel.fontSize = 18
        legendaLabel.fontColor = .white
        legendaLabel.numberOfLines = 0
        legendaLabel.preferredMaxLayoutWidth = size.width - 120
        legendaLabel.horizontalAlignmentMode = .left
        legendaLabel.verticalAlignmentMode = .top
        legendaLabel.position = CGPoint(x: 36, y: legenda.position.y + 42)
        legendaLabel.zPosition = 3
       
        nextButton = SKSpriteNode(imageNamed: "buttonpassion")
        nextButton.scale(to: CGSize(width: 68, height: 64))
        nextButton.position = CGPoint(x: size.width - 52, y: 44)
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
        typeLegenda()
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
                    if isTyping {
                        completeTyping()
                    } else {
                        showNextLegenda()
                    }
                default:
                    break
                }
            }
        }
    }
    
    override func update(_ currentTime: TimeInterval) {
        
    }
    
    func animateNextButton() {
        let displaySize = nextButton.frame.size
        setTexture(SKTexture(imageNamed: "buttonpassionPress"), on: nextButton, size: displaySize)
        nextButton.run(waitForAnimation) {
            setTexture(SKTexture(imageNamed: "buttonpassion"), on: self.nextButton, size: displaySize)
        }
    }
    
    func showNextLegenda() {
        // Depois da última fala, começa o jogo
        guard legendaIndex < legendas.count - 1 else {
            let gameScene = GameScene(size: self.size)
            gameScene.scaleMode = self.scaleMode
            transitionToNextScene(scene: gameScene)
            return
        }
        legendaIndex += 1
        hideIlustracao()
        typeLegenda()
        
        if let playerImage = playerPorLegenda[legendaIndex] {
            setTexture(SKTexture(imageNamed: playerImage), on: player, size: player.frame.size)
        }
    }
    
    func typeLegenda() {
        let texto = legendas[legendaIndex]
        let letras = Array(texto)
        legendaLabel.text = ""
        
        etapaMostrada = -1
        etapasDaFala = (ilustracaoPorLegenda[legendaIndex] ?? []).compactMap { etapa in
            guard let range = texto.range(of: etapa.trecho) else { return nil }
            return (texto.distance(from: texto.startIndex, to: range.lowerBound), etapa.ilustracao)
        }.sorted { $0.posicao < $1.posicao }
        
        var pausas: [Int: TimeInterval] = [:]
        for (trecho, duracao) in pausaDepoisDoTrecho[legendaIndex] ?? [:] {
            if let range = texto.range(of: trecho) {
                pausas[texto.distance(from: texto.startIndex, to: range.upperBound) - 1] = duracao
            }
        }
        
        var actions: [SKAction] = []
        for i in letras.indices {
            actions.append(SKAction.run { [weak self] in
                guard let self else { return }
                self.legendaLabel.text = String(letras[0...i])
                if let etapa = self.etapasDaFala.firstIndex(where: { $0.posicao == i }) {
                    self.etapaMostrada = etapa
                    self.showIlustracao(self.etapasDaFala[etapa].ilustracao)
                }
            })
            actions.append(SKAction.wait(forDuration: typingSpeed + (pausas[i] ?? 0)))
        }
        legendaLabel.run(SKAction.sequence(actions), withKey: "typing")
    }
    
    func completeTyping() {
        legendaLabel.removeAction(forKey: "typing")
        legendaLabel.text = legendas[legendaIndex]
        if let ultima = etapasDaFala.indices.last, etapaMostrada < ultima {
            etapaMostrada = ultima
            showIlustracao(etapasDaFala[ultima].ilustracao)
        }
    }
    
    func showIlustracao(_ ilustracao: Ilustracao) {
        switch ilustracao {
        case .imagens(let imagens):
            showIlustracao(imagens: imagens)
        case .versus(let esquerda, let direita):
            showVersus(esquerda: esquerda, direita: direita)
        }
    }
    
    func showVersus(esquerda: String, direita: String) {
        hideIlustracao()
        
        let container = SKNode()
        container.position = CGPoint(x: size.width * 0.68, y: 265)
        container.zPosition = 1
        addChild(container)
        ilustracao = container
        
        let teamWidth: CGFloat = 230
        let offset: CGFloat = 150
        let slideDuration: TimeInterval = 0.35
        
        func team(_ nome: String, lado: CGFloat) -> SKSpriteNode {
            let texture = SKTexture(imageNamed: nome)
            let textureSize = texture.size()
            let sprite = SKSpriteNode(texture: texture)
            sprite.size = CGSize(width: teamWidth, height: teamWidth * textureSize.height / max(textureSize.width, 1))
            sprite.position = CGPoint(x: lado * (offset + 200), y: 0)
            sprite.alpha = 0
            container.addChild(sprite)
            sprite.run(SKAction.group([
                SKAction.moveTo(x: lado * offset, duration: slideDuration),
                SKAction.fadeIn(withDuration: slideDuration)
            ]))
            return sprite
        }
        
        let timeEsquerda = team(esquerda, lado: -1)
        timeEsquerda.xScale = -1
        _ = team(direita, lado: 1)
        
        let vsLabel = SKLabelNode(text: "VS")
        vsLabel.fontName = appFont
        vsLabel.fontSize = 36
        vsLabel.fontColor = .yellow
        vsLabel.verticalAlignmentMode = .center
        vsLabel.setScale(0)
        container.addChild(vsLabel)
        
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.15, duration: 0.4),
            SKAction.scale(to: 1.0, duration: 0.4)
        ])
        vsLabel.run(SKAction.sequence([
            SKAction.wait(forDuration: slideDuration),
            SKAction.scale(to: 1.3, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.1),
            SKAction.repeatForever(pulse)
        ]))
    }
    
    func showIlustracao(imagens: [String]) {
        guard let primeira = imagens.first else { return }
        if ilustracao != nil && !(ilustracao is SKSpriteNode) {
            hideIlustracao()
        }
        
        let node: SKSpriteNode
        if let atual = ilustracao as? SKSpriteNode {
            node = atual
            node.removeAllActions()
            node.texture = SKTexture(imageNamed: primeira)
            node.size = ilustracaoSize(for: node.texture)
        } else {
            node = SKSpriteNode(texture: SKTexture(imageNamed: primeira))
            node.size = ilustracaoSize(for: node.texture)
            node.position = CGPoint(x: size.width * 0.62, y: 265)
            node.zPosition = 1
            node.setScale(0)
            addChild(node)
            ilustracao = node
        }
        
        let pop = SKAction.sequence([
            SKAction.scale(to: 1.15, duration: 0.2),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        var actions: [SKAction] = [pop]
        
        for nome in imagens.dropFirst() {
            actions.append(SKAction.wait(forDuration: 0.8))
            actions.append(SKAction.run { [weak self, weak node] in
                guard let self, let node else { return }
                let texture = SKTexture(imageNamed: nome)
                node.texture = texture
                node.size = self.ilustracaoSize(for: texture)
            })
            actions.append(pop)
        }
        
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.08, duration: 0.4),
            SKAction.scale(to: 1.0, duration: 0.4)
        ])
        actions.append(SKAction.repeatForever(pulse))
        node.run(SKAction.sequence(actions))
    }
    
    func hideIlustracao() {
        guard let node = ilustracao else { return }
        node.removeAllActions()
        node.run(SKAction.sequence([SKAction.fadeOut(withDuration: 0.2), SKAction.removeFromParent()]))
        ilustracao = nil
    }
    
    func ilustracaoSize(for texture: SKTexture?) -> CGSize {
        let height: CGFloat = 160
        guard let textureSize = texture?.size(), textureSize.height > 0 else {
            return CGSize(width: height, height: height)
        }
        return CGSize(width: height * textureSize.width / textureSize.height, height: height)
    }
    
    func transitionToNextScene(scene: SKScene) {
        self.run(waitForAnimation) {
            self.view?.presentScene(scene)
        }
    }
}
