import Foundation
import AVFoundation
import UIKit

class AccessibilityManager: NSObject, ObservableObject {
    static let shared = AccessibilityManager()
    
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var hapticGenerator: UIImpactFeedbackGenerator?
    
    // Cooldown timers to prevent overlapping/spamming
    private var lastSpeechTime: Date = Date.distantPast
    private let speechCooldown: TimeInterval = 2.0
    
    private var lastHapticTime: Date = Date.distantPast
    
    private override init() {
        super.init()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .voicePrompt, options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch { print("Failed to set up audio session") }
    }
    
    func speak(_ text: String, interrupt: Bool = true) {
        guard !text.isEmpty else { return }
        if interrupt && speechSynthesizer.isSpeaking { speechSynthesizer.stopSpeaking(at: .immediate) }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        if let voice = AVSpeechSynthesisVoice(language: AVSpeechSynthesisVoice.currentLanguageCode()) {
            utterance.voice = voice
        }
        speechSynthesizer.speak(utterance)
    }
    
    func stopSpeaking() {
        if speechSynthesizer.isSpeaking { speechSynthesizer.stopSpeaking(at: .immediate) }
    }
    
    func prepareHaptics() {
        hapticGenerator = UIImpactFeedbackGenerator(style: .heavy)
        hapticGenerator?.prepare()
    }
    
    func pulseHaptic(intensity: CGFloat = 1.0) {
        hapticGenerator?.impactOccurred(intensity: intensity)
    }
    
    func successHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    // MARK: - Spatial Guidance
    
    /// Provides continuous audio/haptic guidance based on face coordinates (0.0 to 1.0).
    func provideSpatialGuidance(centerX: CGFloat, centerY: CGFloat, isLevel: Bool, facesCount: Int) {
        guard facesCount > 0 else {
            // Optional: We could announce "No faces detected" if it's been empty for a long time.
            return
        }
        
        // 1. Calculate distance from the exact center (0.5, 0.5)
        let dx = centerX - 0.5
        let dy = centerY - 0.5
        let distance = sqrt(dx*dx + dy*dy) // Range roughly 0.0 to 0.707
        
        // 2. Continuous Haptic Logic (Metal Detector Style)
        // Closer to center = faster rhythm.
        let hapticDelay: TimeInterval
        if distance < 0.10 {
            hapticDelay = 0.1 // Extremely fast when perfectly centered
        } else if distance < 0.25 {
            hapticDelay = 0.3
        } else if distance < 0.40 {
            hapticDelay = 0.6
        } else {
            hapticDelay = 1.0 // Slow pulse when on the edge
        }
        
        if Date().timeIntervalSince(lastHapticTime) > hapticDelay {
            pulseHaptic(intensity: distance < 0.15 ? 1.0 : 0.6)
            lastHapticTime = Date()
        }
        
        // 3. Spoken Directional Logic (Throttled by cooldown)
        guard Date().timeIntervalSince(lastSpeechTime) > speechCooldown else { return }
        
        // Determine verbal direction
        var instruction = ""
        
        // Thresholds for instructions. 0.35 to 0.65 is the "safe zone".
        if centerX < 0.35 {
            instruction += "Move phone left. "
        } else if centerX > 0.65 {
            instruction += "Move phone right. "
        }
        
        if centerY < 0.35 {
            instruction += "Tilt down. "
        } else if centerY > 0.65 {
            instruction += "Tilt up. "
        }
        
        if instruction.isEmpty {
            if !isLevel {
                instruction = "Level the phone."
            } else {
                instruction = "Hold steady."
            }
        }
        
        speak(instruction, interrupt: true)
        lastSpeechTime = Date()
    }
}
