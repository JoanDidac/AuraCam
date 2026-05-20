import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var cameraManager = CameraManager()
    
    // Scale up fonts significantly for accessibility
    @ScaledMetric var buttonPadding: CGFloat = 30
    
    var body: some View {
        ZStack {
            // Pure Black background for maximum contrast (WCAG AAA)
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 40) {
                
                Text("Welcome to ClearSight AI")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 40)
                    .accessibilityAddTraits(.isHeader)
                
                Text("How would you like to use the camera?")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                // Voice Guided Mode Button (Yellow for extreme contrast)
                Button(action: {
                    selectMode(voiceGuided: true)
                }) {
                    Text("Voice Guided Mode")
                        .font(.title)
                        .fontWeight(.black)
                        .foregroundColor(.black)
                        .padding(buttonPadding)
                        .frame(maxWidth: .infinity)
                        .background(Color.yellow)
                        .cornerRadius(20)
                }
                .accessibilityLabel("Voice Guided Mode. Tap to activate audio descriptions and haptic feedback while taking photos.")
                .accessibilityHint("Recommended for blind or visually impaired users.")
                
                // Standard High-Contrast Mode Button (White on Black)
                Button(action: {
                    selectMode(voiceGuided: false)
                }) {
                    Text("Standard Auto-Capture")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding(buttonPadding)
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                        .cornerRadius(20)
                }
                .accessibilityLabel("Standard Auto-Capture Mode. Tap to use automatic photo capture with large high-contrast buttons.")
                .accessibilityHint("Recommended for elderly users.")
                
                Spacer()
            }
            .padding()
        }
        .onAppear {
            // Optional: Immediately announce welcome if VoiceOver is NOT running to assist blind users, 
            // but for now we rely on Native Screen Readers or await their selection.
            AccessibilityManager.shared.prepareHaptics()
        }
    }
    
    private func selectMode(voiceGuided: Bool) {
        AccessibilityManager.shared.successHaptic()
        
        if voiceGuided {
            AccessibilityManager.shared.speak("Voice Guided Mode Enabled. Starting camera.")
        }
        
        // Ensure permissions before completing
        cameraManager.checkPermissions()
        
        // Wait a slight moment for speech to begin before transitioning
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            appState.completeOnboarding(voiceGuided: voiceGuided)
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView().environmentObject(AppState())
    }
}
