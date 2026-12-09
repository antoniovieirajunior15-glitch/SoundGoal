//
//  SoundManager.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 02/12/26.
//
import Foundation
import AVFoundation
import UIKit

class SoundManager {
    static let shared = SoundManager()
    static let soundTrack = SoundManager()
    private var audioPlayer: AVAudioPlayer?
    private var isPlaying: Bool = false
    var soundEnabled: Bool = true
    
    func playAudio(audio: String, loop: Bool, volume: Float) {
        if(soundEnabled) {
            guard let audioURL = Bundle.main.url(forResource: audio, withExtension: "mp3") else { return }
            do {
                try AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
                audioPlayer = try AVAudioPlayer(contentsOf: audioURL)
                audioPlayer?.volume = volume
                audioPlayer?.numberOfLoops = loop ? -1 : 0
                audioPlayer?.play()
            } catch {
                print("Couldn't play audio. Error \(error)")
            }
        }
    }
    func stopSounds() {
        SoundManager.soundTrack.audioPlayer?.stop()
        SoundManager.shared.audioPlayer?.stop()
        SoundManager.soundTrack.isPlaying = false
    }
    
    func changeSound() {
        SoundManager.shared.soundEnabled.toggle()
        SoundManager.soundTrack.soundEnabled.toggle()
        if(!SoundManager.shared.soundEnabled) {
            SoundManager.shared.stopSounds()
        }
        if(!SoundManager.soundTrack.soundEnabled) {
            SoundManager.soundTrack.stopSounds()
            SoundManager.soundTrack.isPlaying = false
        }
    }
    func playSoundtrack() {
        if(!isPlaying && soundEnabled) {
            playAudio(audio: "mirthaflare-ian-aisling-main-version-22101-02-36", loop: true, volume: 0.5)
            isPlaying = true
        }
    }

    func stopSoundtrack() {
        guard isPlaying, let player = audioPlayer else { return }
        isPlaying = false
        player.setVolume(0, fadeDuration: 0.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            player.stop()
        }
    }
    
    private var buttonPlayer: AVAudioPlayer?
    
    func playButtonSound() {
        guard soundEnabled else { return }
        if buttonPlayer == nil {
            try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
            // O som fica no Assets.xcassets (Data Set "soundsButton");
            // se não estiver lá, tenta o arquivo solto na pasta Sounds.
            if let asset = NSDataAsset(name: "soundsButton") {
                buttonPlayer = try? AVAudioPlayer(data: asset.data, fileTypeHint: AVFileType.mp3.rawValue)
            } else if let url = Bundle.main.url(forResource: "soundsButton", withExtension: "mp3") {
                buttonPlayer = try? AVAudioPlayer(contentsOf: url)
            } else {
                print("soundsButton não encontrado no app")
                return
            }
            buttonPlayer?.volume = 0.5
            buttonPlayer?.prepareToPlay()
        }
        buttonPlayer?.currentTime = 0
        buttonPlayer?.play()
    }
    func playToggleSound() {
        if(soundEnabled) {
            playAudio(audio: "Soundstoggle", loop: false, volume: 0.5)
        }
    }
    

    private var golPlayer: AVAudioPlayer?
 
    private let inicioDoGrito: TimeInterval = 1.6
    func prepareGoalSound() {
        guard golPlayer == nil,
              let url = Bundle.main.url(forResource: "AudioCleaner_Download_SOM DE GRITO DE GOL DA TORCIDA | SOUND OF SCREAMING GOAL BY THE FANS", withExtension: "mp3") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        golPlayer = try? AVAudioPlayer(contentsOf: url)
        golPlayer?.currentTime = inicioDoGrito
        golPlayer?.prepareToPlay()
    }
    
    func playGoalSound() {
        guard soundEnabled else { return }
        prepareGoalSound()
        golPlayer?.volume = 1.0
        golPlayer?.currentTime = inicioDoGrito
        golPlayer?.play()
    }
    
    // Som de "quase": bola na trave ou defesa do goleiro
    private var quasePlayer: AVAudioPlayer?
    
    func prepareNearMissSound() {
        guard quasePlayer == nil,
              let url = Bundle.main.url(forResource: "WhatsApp-Audio-2026-12-04-at-05.14.00-2", withExtension: "mp3") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        quasePlayer = try? AVAudioPlayer(contentsOf: url)
        quasePlayer?.prepareToPlay()
    }
    
    func playNearMissSound() {
        guard soundEnabled else { return }
        prepareNearMissSound()
        quasePlayer?.currentTime = 0
        quasePlayer?.play()
    }
    
    // Som de chute para fora (MISS)
    private var foraPlayer: AVAudioPlayer?
    
    func prepareMissSound() {
        guard foraPlayer == nil,
              let url = Bundle.main.url(forResource: "audiogolparafora", withExtension: "mp3") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        foraPlayer = try? AVAudioPlayer(contentsOf: url)
        foraPlayer?.prepareToPlay()
    }
    
    func playMissSound() {
        guard soundEnabled else { return }
        prepareMissSound()
        foraPlayer?.currentTime = 0
        foraPlayer?.play()
    }
    
    func fadeOutGoalSound(duration: TimeInterval = 1.5) {
        guard let player = golPlayer, player.isPlaying else { return }
        player.setVolume(0, fadeDuration: duration)
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            if player.volume == 0 {
                player.stop()
            }
        }
    }
    
    private var bolaPlayer: AVAudioPlayer?
    
    private func loadBallPlayer() {
        guard bolaPlayer == nil else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        guard let url = Bundle.main.url(forResource: "salamisound-4410596-keychain-rattle-jingle", withExtension: "mp3") else { return }
        bolaPlayer = try? AVAudioPlayer(contentsOf: url)
        bolaPlayer?.numberOfLoops = -1
        bolaPlayer?.volume = 1.0
        bolaPlayer?.prepareToPlay()
    }
    
    // Guizos com volume cheio e centralizados
    func startBallSound() {
        loadBallPlayer()
        bolaPlayer?.volume = 1.0
        bolaPlayer?.pan = 0
        if bolaPlayer?.isPlaying == false {
            bolaPlayer?.play()
        }
    }
    
    func stopBallSound() {
        bolaPlayer?.pause()
    }
    
    // Instruções do treinador tocam mesmo com o som desligado
    private let instrucaoEngine = AVAudioEngine()
    private let instrucaoNode = AVAudioPlayerNode()
    private let instrucaoMixer = AVAudioMixerNode()
    private let instrucaoGanho = AVAudioUnitEQ(numberOfBands: 0)
    private var instrucaoFormato: AVAudioFormat?
    private let ganhoTreinadorDB: Float = 8
    
    private func arquivoInstrucao(_ nome: String) -> AVAudioFile? {
        guard let url = Bundle.main.url(forResource: nome, withExtension: "mp3") else {
            print("Instrução não encontrada: \(nome)")
            return nil
        }
        return try? AVAudioFile(forReading: url)
    }
    
    private func prepararEngine(formato: AVAudioFormat) {
        if instrucaoFormato == nil {
            instrucaoEngine.attach(instrucaoNode)
            instrucaoEngine.attach(instrucaoMixer)
            instrucaoEngine.attach(instrucaoGanho)
            instrucaoGanho.globalGain = ganhoTreinadorDB
            instrucaoEngine.connect(instrucaoNode, to: instrucaoMixer, format: formato)
            instrucaoEngine.connect(instrucaoMixer, to: instrucaoGanho, format: nil)
            instrucaoEngine.connect(instrucaoGanho, to: instrucaoEngine.mainMixerNode, format: nil)
            instrucaoFormato = formato
        }
        if !instrucaoEngine.isRunning {
            try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
            try? instrucaoEngine.start()
        }
    }

    func duracaoInstrucao(_ nome: String) -> TimeInterval {
        guard let arquivo = arquivoInstrucao(nome) else { return 0 }
        return Double(arquivo.length) / arquivo.processingFormat.sampleRate
    }
    
    // pan: -1 só no fone esquerdo, 0 nos dois, 1 só no fone direito.
    @discardableResult
    func playInstruction(_ nome: String, pan: Float = 0) -> TimeInterval {
        guard let arquivo = arquivoInstrucao(nome) else { return 0 }
        prepararEngine(formato: arquivo.processingFormat)
        guard instrucaoEngine.isRunning else { return 0 }
        
        instrucaoNode.stop()
        instrucaoNode.pan = pan
        instrucaoNode.scheduleFile(arquivo, at: nil)
        instrucaoNode.play()
        return Double(arquivo.length) / arquivo.processingFormat.sampleRate
    }
    
    func stopInstruction() {
        instrucaoNode.stop()
    }
    
    func fonesConectados() -> Bool {
        let fones: [AVAudioSession.Port] = [.headphones, .bluetoothA2DP, .bluetoothLE, .bluetoothHFP]
        return AVAudioSession.sharedInstance().currentRoute.outputs.contains { fones.contains($0.portType) }
    }
}

