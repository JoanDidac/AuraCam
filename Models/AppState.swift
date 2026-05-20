import SwiftUI
import Combine

/// Manages the global state of the application.
class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool = false
    @Published var isVoiceGuidanceEnabled: Bool = false
    
    // Store user preferences in UserDefaults
    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.isVoiceGuidanceEnabled = UserDefaults.standard.bool(forKey: "isVoiceGuidanceEnabled")
    }
    
    func completeOnboarding(voiceGuided: Bool) {
        self.isVoiceGuidanceEnabled = voiceGuided
        self.hasCompletedOnboarding = true
        
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        UserDefaults.standard.set(voiceGuided, forKey: "isVoiceGuidanceEnabled")
    }
}
