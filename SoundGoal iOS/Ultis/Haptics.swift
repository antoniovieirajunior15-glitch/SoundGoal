//
//  Haptics.swift
//  SoundGoal iOS
//
//  Created by Antonio Gilvan Costa Vieira Junior on 02/12/26.
//

import Foundation
import UIKit

enum HapticFeedbackStrength {
    case light
    case medium
    case heavy
    case soft
    case rigid
    
    fileprivate var style: UIImpactFeedbackGenerator.FeedbackStyle {
        switch self {
        case .light, .soft:
            return .light
        case .medium:
            return .medium
        case .heavy, .rigid:
            return .heavy
        }
    }
}

// Sequência de vibrações
func vibratePattern(_ strengths: [HapticFeedbackStrength], interval: TimeInterval) {
    for (i, strength) in strengths.enumerated() {
        DispatchQueue.main.asyncAfter(deadline: .now() + interval * Double(i)) {
            vibrate(with: strength)
        }
    }
}

func vibrate(with strength: HapticFeedbackStrength) {
    if(UserConfig.shared.vibration) {
        if #available(iOS 10.0, *) {
            let generator = UIImpactFeedbackGenerator(style: strength.style)
            generator.prepare()
            generator.impactOccurred()
        }
    }
}
