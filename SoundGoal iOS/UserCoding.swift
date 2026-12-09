//
//  UserCoding.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 02/12/26.
//

import Foundation

class UserConfig {
    static let shared: UserConfig = UserConfig()
    var vibration: Bool
    var userPause: Bool
    var isPlayingSoundtrack: Bool
    
    init() {
        self.vibration = true
        self.userPause = false
        self.isPlayingSoundtrack = false
    }
    

    func changeVibration() {
        vibration.toggle()
    }
    func changePause() {
        userPause.toggle()
    }
}
