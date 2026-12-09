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
    var rede: SKSpriteNode
    var overlay: SKSpriteNode
    
    static let redeRect = CGRect(x: 0.263, y: 0.401, width: 0.481, height: 0.35)
    let redeColumns = 8
    let redeRows = 6
    let cardNames = ["card1", "card2", "card3"]
    var cards: [SKSpriteNode] = []
    var cardsDone = false
   
    var card4: SKSpriteNode?
    var cardsBusy = false
    var bola: SKSpriteNode
    var bolaStart: CGPoint
    var canKick = false
    
   
    let maxChutes = 5
    var chutesFeitos = 0
    var gols = 0
    
    var placarLabel: SKLabelNode?
    var telaFinal: SKNode?
    var tentarDeNovoButton: SKSpriteNode?
    
    var exitButton: SKSpriteNode?
    var telaModo: SKNode?
    var semFoneButton: SKNode?
    
    var comFoneButton: SKNode?
    var usarFone = false
    var isHoldingBall = false
    var dragStart: CGPoint = .zero
    
    enum Fase {
        case aguardando
        case procurando
        case instruindo
        case prontoParaChutar
    }
    var fase: Fase = .aguardando
    var telaPreta: SKSpriteNode
    var direcaoTreinador: CGFloat = 1
    let goleiroCentroX: CGFloat
    var ladoGoleiro: CGFloat = 1
    let goleiroTamanho: CGSize
    let goleiroPuloTextures = (1...12).map { SKTexture(imageNamed: "golei\($0)") }
    let goleiroEscalaPulo: CGFloat
    
    let instrucaoEsquerda = "LEFT! LEFT! KICK TO THE LEFT!"
    let instrucaoDireita = "RIGHT!RIGHT! KICK TO THE RIGHT!"
    let instrucaoMeio = "MIDDLE! MIDDLE! SHOOT STRAIGHT AHEAD!"
    let instrucoesDeChute = ["NOW! SHOOT!", "GO! GO! GO!"]
    
    let bolaGirandoTextures = ["bolagirando1", "bolagirando2", "bolagirando3", "bolagirando 4", "bolagirando5"]
        .map { SKTexture(imageNamed: $0) }
    var bolaFrame = 0
    var lastTouch: CGPoint = .zero
    var distanciaGiro: CGFloat = 0

    let distanciaPorQuadro: CGFloat = 10
    
    override init(size: CGSize) {
        background = SKSpriteNode(imageNamed: "menuBackground")
        background.scale(to: size)
        background.position = CGPoint(x: size.width/2, y: size.height/2)
        background.zPosition = -1
        background.name = "background"

        let redeRect = GameScene.redeRect
        rede = SKSpriteNode(texture: SKTexture(rect: redeRect, in: SKTexture(imageNamed: "menuBackground")))
        rede.size = CGSize(width: size.width * redeRect.width, height: size.height * redeRect.height)
        rede.position = CGPoint(x: size.width * redeRect.midX, y: size.height * redeRect.midY)
        rede.zPosition = 0
        rede.subdivisionLevels = 2
        
        goleiro = SKSpriteNode(imageNamed: "goleiro1")
        let goleiroHeight = 116 * size.height / 401
        goleiroTamanho = CGSize(width: goleiroHeight * 382 / 366, height: goleiroHeight)
        goleiro.scale(to: goleiroTamanho)
        goleiroEscalaPulo = goleiroHeight * (295 / 366) / 313
        goleiroCentroX = size.width * 0.509
        goleiro.position = CGPoint(x: goleiroCentroX, y: size.height * 0.514)
        goleiro.zPosition = 1
        goleiro.name = "goleiro"
        
        overlay = SKSpriteNode(color: .black, size: size)
        overlay.position = CGPoint(x: size.width/2, y: size.height/2)
        overlay.zPosition = 5
        overlay.alpha = 0
        
        telaPreta = SKSpriteNode(color: .black, size: size)
        telaPreta.position = CGPoint(x: size.width/2, y: size.height/2)
        telaPreta.zPosition = 15
        telaPreta.alpha = 0
        
        bolaStart = CGPoint(x: size.width/2, y: size.height * 0.17)
        bola = SKSpriteNode(imageNamed: "bola")
        bola.scale(to: CGSize(width: size.height * 0.2, height: size.height * 0.2))
        bola.position = bolaStart
        bola.zPosition = 2
        bola.alpha = 0
        bola.name = "bola"
        
        super.init(size: size)
        let escurecer = SKSpriteNode(color: backgroundColor, size: size)
        escurecer.position = background.position
        escurecer.zPosition = 0.5
        escurecer.alpha = 0.3
        
        addChild(background)
        addChild(rede)
        addChild(escurecer)
        addChild(goleiro)
        addChild(bola)
        addChild(overlay)
        addChild(telaPreta)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        run(SKAction.wait(forDuration: 0.5)) { [weak self] in
            self?.showNextCard()
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if cardsDone {
            if telaModo != nil {
                guard let location = touches.first?.location(in: self) else { return }
                if let botao = semFoneButton, botao.contains(location) {
                    escolherModo(comFone: false, botao: botao)
                } else if let botao = comFoneButton, botao.contains(location) {
                    escolherModo(comFone: true, botao: botao)
                }
                return
            }
            
            if telaFinal != nil {
                guard let location = touches.first?.location(in: self) else { return }
                if let button = tentarDeNovoButton, button.contains(location) {
                    pressButton(button, pressed: "tentadnvPre") { [weak self] in
                        self?.restartRound()
                    }
                } else if let button = exitButton, button.contains(location) {
                    pressButton(button, pressed: "exitPre") { [weak self] in
                        self?.exitToMenu()
                    }
                }
                return
            }
            
            guard let location = touches.first?.location(in: self) else { return }
            switch fase {
            case .procurando:
                if pertoDaBola(location) {
                    acharBola(em: location)
                }
            case .instruindo, .prontoParaChutar:
                guard pertoDaBola(location) else { return }
                segurarBola(em: location)
            case .aguardando:
                break
            }
            return
        }
        
        guard !cardsBusy, cards.allSatisfy({ !$0.hasActions() }) else { return }
        
        vibrate(with: .light)
        SoundManager.shared.playButtonSound()
        
        if cards.count < cardNames.count && card4 == nil {
            showNextCard()
        } else if card4 == nil {
            hideCards { [weak self] in
                self?.showCard4()
            }
        } else {
            hideCard4()
        }
    }
    
    // A bola acompanha o dedo so na parte de baixo do campo
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if fase == .procurando, let location = touches.first?.location(in: self) {
            if pertoDaBola(location) {
                acharBola(em: location)
            }
            return
        }
        
        guard isHoldingBall, let location = touches.first?.location(in: self) else { return }
        
        let movimento = hypot(location.x - lastTouch.x, location.y - lastTouch.y)
        distanciaGiro += movimento
        lastTouch = location
        
        if movimento > 0 {
            SoundManager.shared.startBallSound()
            removeAction(forKey: "pararSomBola")
            run(SKAction.sequence([
                SKAction.wait(forDuration: 0.15),
                SKAction.run { SoundManager.shared.stopBallSound() }
            ]), withKey: "pararSomBola")
        }
        while distanciaGiro >= distanciaPorQuadro {
            distanciaGiro -= distanciaPorQuadro
            bolaFrame = (bolaFrame + 1) % bolaGirandoTextures.count
            bola.texture = bolaGirandoTextures[bolaFrame]
        }
        
        bola.position = CGPoint(
            x: min(max(location.x, size.width * 0.1), size.width * 0.9),
            y: min(max(location.y, size.height * 0.08), size.height * 0.3)
        )
    }
    
    // Ao soltar, chuta na direção em que o dedo foi arrastado
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Tirou o dedo enquanto procurava: a bola fica em silêncio
        if fase == .procurando {
            SoundManager.shared.stopBallSound()
            return
        }
        
        guard isHoldingBall, let location = touches.first?.location(in: self) else { return }
        isHoldingBall = false
        SoundManager.shared.stopBallSound()
        
        let direction = CGVector(dx: location.x - dragStart.x, dy: location.y - dragStart.y)
        if fase == .prontoParaChutar && canKick && direction.dy > 20 {
            kick(direction: direction)
        }
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if fase == .procurando {
            SoundManager.shared.stopBallSound()
        }
        guard isHoldingBall else { return }
        isHoldingBall = false
        SoundManager.shared.stopBallSound()
    }
    
    override func update(_ currentTime: TimeInterval) {
        
    }
    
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
    
    func hideCards(completion: @escaping () -> Void) {
        cardsBusy = true
        let total = cards.count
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
        run(SKAction.wait(forDuration: 0.35 + Double(total) * 0.08), completion: completion)
    }
    
    func showCard4() {
        let texture = SKTexture(imageNamed: "card4")
        let card = SKSpriteNode(texture: texture)
        let cardHeight = size.height * 0.6
        let textureSize = texture.size()
        card.size = CGSize(width: cardHeight * textureSize.width / max(textureSize.height, 1), height: cardHeight)
        card.position = CGPoint(x: size.width/2, y: size.height/2)
        card.zPosition = 10
        card.setScale(0)
        card.alpha = 0
        card.zRotation = -0.1
        addChild(card)
        card4 = card
        
        card.run(SKAction.group([
            SKAction.fadeIn(withDuration: 0.2),
            SKAction.rotate(toAngle: 0, duration: 0.35),
            SKAction.sequence([
                SKAction.scale(to: 1.1, duration: 0.25),
                SKAction.scale(to: 1.0, duration: 0.1)
            ])
        ])) { [weak self] in
            self?.cardsBusy = false
        }
    }
    

    func hideCard4() {
        guard let card = card4 else { return }
        cardsBusy = true
        cardsDone = true
        let saida = SKAction.group([
            SKAction.moveBy(x: 0, y: size.height, duration: 0.35),
            SKAction.fadeOut(withDuration: 0.35)
        ])
        saida.timingMode = .easeIn
        card.run(SKAction.sequence([saida, SKAction.removeFromParent()]))
        run(SKAction.wait(forDuration: 0.35)) { [weak self] in
            self?.showTelaModo()
        }
    }
    
    func showTelaModo() {
        let tela = SKNode()
        tela.zPosition = 30
        addChild(tela)
        telaModo = tela
        
        let titulo = SKLabelNode(text: "How do you want to play?")
        titulo.fontName = appFont
        titulo.fontSize = 32
        titulo.fontColor = .yellow
        titulo.verticalAlignmentMode = .center
        titulo.position = CGPoint(x: size.width/2, y: size.height * 0.75)
        tela.addChild(titulo)
        
        let semFone = criarBotaoModo(texto: "Without headphones",
                                     descricao: "Coach on the speaker",
                                     x: size.width/2 - 150)
        semFone.name = "semFone"
        tela.addChild(semFone)
        semFoneButton = semFone
        
        let comFone = criarBotaoModo(texto: "With headphones",
                                     descricao: "Coach in your left or right ear",
                                     x: size.width/2 + 150)
        comFone.name = "comFone"
        tela.addChild(comFone)
        comFoneButton = comFone
        
        for (i, node) in [titulo, semFone, comFone].enumerated() {
            node.setScale(0)
            node.run(SKAction.sequence([
                SKAction.wait(forDuration: Double(i) * 0.12),
                SKAction.scale(to: 1.15, duration: 0.15),
                SKAction.scale(to: 1.0, duration: 0.1)
            ]))
        }
        cardsBusy = false
    }
    func criarBotaoModo(texto: String, descricao: String, x: CGFloat) -> SKNode {
        let botao = SKNode()
        botao.position = CGPoint(x: x, y: size.height * 0.45)
        
        let fundo = SKShapeNode(rectOf: CGSize(width: 270, height: 64), cornerRadius: 14)
        fundo.fillColor = UIColor(red: 0.18, green: 0.75, blue: 0.25, alpha: 1)
        fundo.strokeColor = .white
        fundo.lineWidth = 3
        botao.addChild(fundo)
        
        let label = SKLabelNode(text: texto)
        label.fontName = appFont
        label.fontSize = 18
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        botao.addChild(label)
        
        let detalhe = SKLabelNode(text: descricao)
        detalhe.fontName = appFont
        detalhe.fontSize = 13
        detalhe.fontColor = .lightGray
        detalhe.verticalAlignmentMode = .center
        detalhe.position = CGPoint(x: 0, y: -55)
        botao.addChild(detalhe)
        
        return botao
    }
    
    func escolherModo(comFone: Bool, botao: SKNode) {
        guard !botao.hasActions() else { return }
        vibrate(with: .light)
        SoundManager.shared.playButtonSound()
        usarFone = comFone
        
        botao.run(SKAction.sequence([
            SKAction.scale(to: 0.92, duration: 0.08),
            SKAction.scale(to: 1.0, duration: 0.08)
        ])) { [weak self] in
            guard let self else { return }
            self.telaModo?.removeFromParent()
            self.telaModo = nil
            self.semFoneButton = nil
            self.comFoneButton = nil
            self.overlay.run(SKAction.fadeOut(withDuration: 0.35)) { [weak self] in
                self?.startGame()
                if comFone && !SoundManager.shared.fonesConectados() {
                    self?.mostrarDica("Connect your headphones!", alturaRelativa: 0.78)
                }
            }
        }
    }
    
    func startGame() {
        SoundManager.soundTrack.stopSoundtrack()
        SoundManager.shared.prepareGoalSound()
        SoundManager.shared.prepareNearMissSound()
        SoundManager.shared.prepareMissSound()
        
        let label = SKLabelNode(text: "")
        label.fontName = appFont
        label.fontSize = 20
        label.fontColor = .white
        label.horizontalAlignmentMode = .left
        label.verticalAlignmentMode = .top
        label.position = CGPoint(x: 24, y: size.height - 16)
        label.zPosition = 20
        addChild(label)
        placarLabel = label
        atualizarPlacar()
        
        comecarChute()
    }
    
    func atualizarPlacar() {
        placarLabel?.text = "Kicks: \(chutesFeitos)/\(maxChutes)   Goals: \(gols)"
    }
    
    var bolaScale: CGFloat {
        let textureHeight = bola.texture?.size().height ?? 1
        return (size.height * 0.2) / max(textureHeight, 1)
    }
    
    enum KickResult {
        case goal, saved, miss, post
    }
    
    func kick(direction: CGVector) {
        canKick = false
        fase = .aguardando
        chutesFeitos += 1
        
        
        removeAction(forKey: "treinador")
        SoundManager.shared.stopInstruction()
        telaPreta.run(SKAction.fadeOut(withDuration: 0.25))
        SoundManager.shared.playButtonSound()
        vibrate(with: .medium)
        
     
        let targetY = size.height * 0.58
        let t = (targetY - bola.position.y) / direction.dy
        let targetX = bola.position.x + direction.dx * t
        let traveEsquerda = size.width * 0.255
        let traveDireita = size.width * 0.745
        let alcanceGoleiro = goleiroTamanho.width * 0.45
        let goleiroAlvoX = goleiroCentroX + ladoGoleiro * size.width * 0.13
        let margemTrave = size.width * 0.025
        
        let result: KickResult
        if abs(targetX - traveEsquerda) < margemTrave || abs(targetX - traveDireita) < margemTrave {
            result = .post
        } else if targetX < traveEsquerda || targetX > traveDireita {
            result = .miss
        } else if abs(targetX - goleiroAlvoX) < alcanceGoleiro {
            result = .saved
        } else {
            result = .goal
        }
        
    
        mergulharGoleiro(paraX: goleiroAlvoX)
        
        let duration: TimeInterval = 0.45
        let move = SKAction.move(to: CGPoint(x: targetX, y: targetY), duration: duration)
        move.timingMode = .easeOut
        let voo = SKAction.group([
            move,
            SKAction.scale(to: bolaScale * 0.4, duration: duration),
            SKAction.rotate(byAngle: -.pi * 4, duration: duration),
            // Continua girando com os quadros durante o voo
            SKAction.animate(with: bolaGirandoTextures + bolaGirandoTextures,
                             timePerFrame: duration / Double(bolaGirandoTextures.count * 2))
        ])
        
        var depois: SKAction
        switch result {
        case .goal:
            depois = SKAction.sequence([
                SKAction.run { [weak self] in
                    self?.balancarRede(em: CGPoint(x: targetX, y: targetY))
                    // Comemoração: três vibrações fortes e o grito da torcida quando a bola entra
                    vibratePattern([.heavy, .heavy, .heavy], interval: 0.12)
                    SoundManager.shared.playGoalSound()
                },
                SKAction.moveBy(x: 0, y: 6, duration: 0.08),
                SKAction.moveBy(x: 0, y: -6, duration: 0.08)
            ])
        case .saved:
            depois = SKAction.sequence([
                SKAction.run { SoundManager.shared.playNearMissSound() },
                SKAction.group([
                    SKAction.moveBy(x: direction.dx > 0 ? -60 : 60, y: -size.height * 0.3, duration: 0.4),
                    SKAction.scale(to: bolaScale * 0.7, duration: 0.4)
                ])
            ])
        case .post:
            // Bate na trave
            let paraFora: CGFloat = targetX < size.width / 2 ? -1 : 1
            depois = SKAction.sequence([
                SKAction.run {
                    vibratePattern([.rigid, .light], interval: 0.08)
                    SoundManager.shared.playNearMissSound()
                },
                SKAction.group([
                    SKAction.moveBy(x: paraFora * 70, y: -size.height * 0.2, duration: 0.35),
                    SKAction.scale(to: bolaScale * 0.6, duration: 0.35),
                    SKAction.fadeOut(withDuration: 0.35)
                ])
            ])
        case .miss:
            // Passa para fora e some, com o som de chute para fora
            depois = SKAction.group([
                SKAction.run { SoundManager.shared.playMissSound() },
                SKAction.moveBy(x: direction.dx > 0 ? 80 : -80, y: 20, duration: 0.3),
                SKAction.fadeOut(withDuration: 0.3)
            ])
        }
        
        bola.run(SKAction.sequence([voo, depois])) { [weak self] in
            self?.showResult(result)
        }
    }
    
    func mergulharGoleiro(paraX alvoX: CGFloat) {
        let lado: CGFloat = alvoX < goleiroCentroX ? -1 : 1
        goleiro.removeAllActions()
        
        // Troca para os quadros do pulo, mantendo a mesma escala de pixel em todos
        if let primeiro = goleiroPuloTextures.first {
            goleiro.texture = primeiro
            goleiro.size = primeiro.size()
        }
        goleiro.xScale = goleiroEscalaPulo * lado
        goleiro.yScale = goleiroEscalaPulo
        
        let tempoPorQuadro: TimeInterval = 0.05
        let quadros = SKAction.animate(with: goleiroPuloTextures, timePerFrame: tempoPorQuadro,
                                       resize: true, restore: false)
    
        let deslize = SKAction.moveTo(x: alvoX, duration: 0.3)
        deslize.timingMode = .easeOut
        let salto = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 10, duration: 0.15),
            SKAction.moveBy(x: 0, y: -10, duration: 0.15)
        ])
        let movimento = SKAction.sequence([
            SKAction.wait(forDuration: tempoPorQuadro * 3),
            SKAction.group([deslize, salto])
        ])
        
        goleiro.run(SKAction.group([quadros, movimento]), withKey: "mergulho")
    }
    
    func redeWarp(impacto: SIMD2<Float>, forca: Float) -> SKWarpGeometryGrid {
        var source: [SIMD2<Float>] = []
        var destination: [SIMD2<Float>] = []
        for row in 0...redeRows {
            for col in 0...redeColumns {
                let point = SIMD2<Float>(Float(col) / Float(redeColumns), Float(row) / Float(redeRows))
                source.append(point)
                
                let isBorda = row == 0 || row == redeRows || col == 0 || col == redeColumns
                if isBorda {
                    destination.append(point)
                } else {
                    let delta = impacto - point
                    let distancia = (delta * delta).sum().squareRoot()
                    let falloff = max(0, 1 - distancia / 0.6)
                    destination.append(point + delta * forca * falloff)
                }
            }
        }
        return SKWarpGeometryGrid(columns: redeColumns, rows: redeRows,
                                  sourcePositions: source, destinationPositions: destination)
    }
    
    func balancarRede(em ponto: CGPoint) {
        let impacto = SIMD2<Float>(
            Float((ponto.x - rede.frame.minX) / rede.frame.width),
            Float((ponto.y - rede.frame.minY) / rede.frame.height)
        )
        let repouso = SKWarpGeometryGrid(columns: redeColumns, rows: redeRows)
        rede.warpGeometry = repouso
        
        let warps = [
            redeWarp(impacto: impacto, forca: 0.45),
            redeWarp(impacto: impacto, forca: -0.2),
            redeWarp(impacto: impacto, forca: 0.15),
            redeWarp(impacto: impacto, forca: -0.05),
            repouso
        ]
        if let balanco = SKAction.animate(withWarps: warps, times: [0.08, 0.22, 0.36, 0.48, 0.6]) {
            rede.run(balanco)
        }
    }
    
    func showResult(_ result: KickResult) {
        let texto: String
        let cor: UIColor
        switch result {
        case .goal:
            texto = "GOAL!"
            cor = .yellow
            gols += 1
        case .saved:
            texto = "SAVED!"
            cor = .white
        case .miss:
            texto = "MISS!"
            cor = .red
        case .post:
            texto = "POST!"
            cor = .orange
        }
        
        let label = SKLabelNode(text: texto)
        label.fontName = appFont
        label.fontSize = 56
        label.fontColor = cor
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: size.width/2, y: size.height * 0.8)
        label.zPosition = 20
        label.setScale(0)
        addChild(label)
        atualizarPlacar()
        
        let tempoNaTela: TimeInterval
        switch result {
        case .goal: tempoNaTela = 3.5
        case .saved, .post: tempoNaTela = 1.5
        case .miss: tempoNaTela = 1.0
        }
        label.run(SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.1),
            SKAction.wait(forDuration: tempoNaTela),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ])) { [weak self] in
            guard let self else { return }
            // Acabaram os chutes vai mostra o resultado da rodada
            if self.chutesFeitos >= self.maxChutes {
                self.showTelaFinal()
            } else {
                self.comecarChute()
            }
        }
    }
    
    // Tela de fim de rodada: parabéns, quantidade de gols e os botões
    func showTelaFinal() {
        bola.run(SKAction.fadeOut(withDuration: 0.2))
        overlay.run(SKAction.fadeAlpha(to: 0.6, duration: 0.3))
        
        let tela = SKNode()
        tela.zPosition = 30
        addChild(tela)
        telaFinal = tela
        
        // Mensagem muda conforme a quantidade de gols
        let mensagem: String
        switch gols {
        case 0: mensagem = "Try harder!"
        case 1...2: mensagem = "Good try!"
        case 3..<maxChutes: mensagem = "Great job!"
        default: mensagem = "Congratulations!"
        }
        
        let titulo = SKLabelNode(text: mensagem)
        titulo.fontName = appFont
        titulo.fontSize = 48
        titulo.fontColor = gols == 0 ? .white : .yellow
        titulo.verticalAlignmentMode = .center
        titulo.position = CGPoint(x: size.width/2, y: size.height * 0.72)
        tela.addChild(titulo)
        
        let placar = SKLabelNode(text: "You scored \(gols) of \(maxChutes) goals!")
        placar.fontName = appFont
        placar.fontSize = 24
        placar.fontColor = .white
        placar.verticalAlignmentMode = .center
        placar.position = CGPoint(x: size.width/2, y: size.height * 0.54)
        tela.addChild(placar)
        
        let buttonSize = CGSize(width: 220, height: 220 * 779 / 2018)
        let tentar = SKSpriteNode(imageNamed: "tentadnv")
        tentar.scale(to: buttonSize)
        tentar.position = CGPoint(x: size.width/2 - 130, y: size.height * 0.28)
        tela.addChild(tentar)
        tentarDeNovoButton = tentar
        
        let sair = SKSpriteNode(imageNamed: "exit")
        sair.scale(to: buttonSize)
        sair.position = CGPoint(x: size.width/2 + 130, y: size.height * 0.28)
        tela.addChild(sair)
        exitButton = sair
        

        for (i, node) in [titulo, placar, tentar, sair].enumerated() {
            let escalaFinal = node.xScale
            node.setScale(0)
            node.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.3 + Double(i) * 0.12),
                SKAction.scale(to: escalaFinal * 1.15, duration: 0.15),
                SKAction.scale(to: escalaFinal, duration: 0.1)
            ]))
        }
    }
    
    func pressButton(_ button: SKSpriteNode, pressed: String, action: @escaping () -> Void) {
        guard !button.hasActions() else { return }
        vibrate(with: .light)
        SoundManager.shared.playButtonSound()
        setTexture(SKTexture(imageNamed: pressed), on: button, size: button.frame.size)
        button.run(waitForAnimation, completion: action)
    }
    
    func restartRound() {
        telaFinal?.removeFromParent()
        telaFinal = nil
        tentarDeNovoButton = nil
        exitButton = nil
        chutesFeitos = 0
        gols = 0
        atualizarPlacar()
        overlay.run(SKAction.fadeOut(withDuration: 0.3))
        comecarChute()
    }
    
    func exitToMenu() {
        SoundManager.shared.fadeOutGoalSound(duration: 0.3)
        SoundManager.shared.stopInstruction()
        SoundManager.shared.stopBallSound()
        let menuScene = MenuScene(size: self.size)
        menuScene.scaleMode = self.scaleMode
        view?.presentScene(menuScene)
    }
    

    func comecarChute() {
        SoundManager.shared.fadeOutGoalSound()
        fase = .aguardando
        canKick = false
        isHoldingBall = false
        
        // Sorteia o lado que o treinador vai mandar chutar e que o goleiro vai
        direcaoTreinador = [-1, 0, 1].randomElement() ?? 0
        ladoGoleiro = direcaoTreinador == 0 ? (Bool.random() ? -1 : 1) : -direcaoTreinador
        
        telaPreta.run(SKAction.fadeIn(withDuration: 0.5)) { [weak self] in
            guard let self else { return }
            self.goleiro.removeAllActions()
            self.goleiro.texture = SKTexture(imageNamed: "goleiro1")
            self.goleiro.size = self.goleiro.texture?.size() ?? self.goleiroTamanho
            self.goleiro.scale(to: self.goleiroTamanho)
            self.goleiro.position.x = self.goleiroCentroX
            self.bola.removeAllActions()
            self.bola.texture = SKTexture(imageNamed: "bola")
            self.bolaFrame = 0
            self.bola.zRotation = 0
            self.bola.setScale(self.bolaScale)
            self.bola.alpha = 1
            self.bola.position = CGPoint(
                x: CGFloat.random(in: self.size.width * 0.15...self.size.width * 0.85),
                y: CGFloat.random(in: self.size.height * 0.1...self.size.height * 0.28)
            )
            self.fase = .procurando
            self.mostrarDica("Find the ball!")
        }
    }
    
    // Considera em cima da bola um raio um pouco maior que ela, para facilitar no escuro
    func pertoDaBola(_ ponto: CGPoint) -> Bool {
        hypot(ponto.x - bola.position.x, ponto.y - bola.position.y) < size.height * 0.12
    }
    
    func acharBola(em location: CGPoint) {
        fase = .instruindo
        vibratePattern([.medium, .medium], interval: 0.1)
        SoundManager.shared.stopBallSound()
        segurarBola(em: location)
        
        let direcao: String
        switch direcaoTreinador {
        case ..<0: direcao = instrucaoEsquerda
        case 0: direcao = instrucaoMeio
        default: direcao = instrucaoDireita
        }
        // Com fone: esquerda só no fone esquerdo, direita só no direito, meio nos dois
        let pan: Float = usarFone ? Float(direcaoTreinador) : 0
        let chute = instrucoesDeChute.randomElement() ?? "NOW! SHOOT!"
        let duracaoDirecao = SoundManager.shared.duracaoInstrucao(direcao)
        let duracaoChute = SoundManager.shared.duracaoInstrucao(chute)
        
        let falarDirecao = SKAction.run { SoundManager.shared.playInstruction(direcao, pan: pan) }
        let falarChute = SKAction.run { SoundManager.shared.playInstruction(chute, pan: pan) }
        let liberarChute = SKAction.run { [weak self] in
            guard let self else { return }
            self.fase = .prontoParaChutar
            self.canKick = true
            if self.isHoldingBall {
                self.dragStart = self.lastTouch
            }
        }
        let rodada = SKAction.sequence([
            falarDirecao,
            SKAction.wait(forDuration: duracaoDirecao + 0.2),
            falarChute,
            SKAction.wait(forDuration: duracaoChute + 0.6)
        ])
        
        run(SKAction.sequence([
            falarDirecao,
            SKAction.wait(forDuration: duracaoDirecao + 0.2),
            falarChute,
            liberarChute,
            SKAction.wait(forDuration: duracaoChute + 0.6),
            SKAction.repeatForever(rodada)
        ]), withKey: "treinador")
    }
    
    func segurarBola(em location: CGPoint) {
        isHoldingBall = true
        dragStart = location
        lastTouch = location
        distanciaGiro = 0
        vibrate(with: .light)
        bola.run(SKAction.scale(to: bolaScale * 1.15, duration: 0.1))
    }
    
    func mostrarDica(_ texto: String, alturaRelativa: CGFloat = 0.62) {
        let label = SKLabelNode(text: texto)
        label.fontName = appFont
        label.fontSize = 22
        label.fontColor = .gray
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: size.width/2, y: size.height * alturaRelativa)
        label.zPosition = 20
        label.alpha = 0
        addChild(label)
        label.run(SKAction.sequence([
            SKAction.fadeIn(withDuration: 0.3),
            SKAction.wait(forDuration: 2.0),
            SKAction.fadeOut(withDuration: 0.5),
            SKAction.removeFromParent()
        ]))
    }
}
