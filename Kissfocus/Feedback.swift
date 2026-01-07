import AudioToolbox
import UIKit

enum Feedback {
    static func success(soundEnabled: Bool, hapticsEnabled: Bool) {
        if hapticsEnabled {
            let gen = UINotificationFeedbackGenerator()
            gen.prepare()
            gen.notificationOccurred(.success)
        }
        if soundEnabled {
            AudioServicesPlaySystemSound(1108) // "Tink"
        }
    }

    static func click(soundEnabled: Bool, hapticsEnabled: Bool) {
        if hapticsEnabled {
            let gen = UIImpactFeedbackGenerator(style: .light)
            gen.prepare()
            gen.impactOccurred()
        }
        if soundEnabled {
            AudioServicesPlaySystemSound(1104) // "Tock"
        }
    }

    static func warning(soundEnabled: Bool, hapticsEnabled: Bool) {
        if hapticsEnabled {
            let gen = UINotificationFeedbackGenerator()
            gen.prepare()
            gen.notificationOccurred(.warning)
        }
        if soundEnabled {
            AudioServicesPlaySystemSound(1053)
        }
    }
}


