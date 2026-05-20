import SwiftUI
import AVFoundation

struct CameraView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var cameraManager = CameraManager()
    @State private var showGallery = false
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            if cameraManager.permissionGranted {
                // The Native Camera Feed
                CameraPreviewView(session: cameraManager.captureSession)
                    .edgesIgnoringSafeArea(.all)
                    // The entire screen is a gesture target
                    .onTapGesture(count: 2) {
                        manualCaptureOverride()
                    }
                    .accessibilityLabel("Camera Viewfinder. Double tap to force capture.")
                
                // Accessible UI Overlay
                VStack {
                    HStack {
                        // Gallery Button
                        Button(action: {
                            showGallery = true
                        }) {
                            Image(systemName: "photo.on.rectangle.angled")
                                .font(.system(size: 40))
                                .foregroundColor(.black)
                                .padding()
                                .background(Color.yellow)
                                .clipShape(Circle())
                        }
                        .padding()
                        .accessibilityLabel("Open Gallery")
                        .fullScreenCover(isPresented: $showGallery) {
                            GalleryView()
                        }
                        
                        Spacer()
                        // Settings / Back button
                        Button(action: {
                            appState.hasCompletedOnboarding = false
                            cameraManager.stopSession()
                        }) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.yellow)
                                .padding()
                                .background(Color.black.opacity(0.7))
                                .clipShape(Circle())
                        }
                        .padding()
                        .accessibilityLabel("Settings")
                    }
                    Spacer()
                    
                    // Temporary visual indicator for testing
                    Text("Auto-Capture Active")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding()
                        .background(Color.yellow)
                        .foregroundColor(.black)
                        .cornerRadius(15)
                        .padding(.bottom, 40)
                }
                
            } else {
                VStack {
                    Text("Camera Access Required")
                        .font(.title)
                        .foregroundColor(.white)
                        .padding()
                    
                    Button("Grant Access") {
                        cameraManager.checkPermissions()
                    }
                    .font(.title2)
                    .padding()
                    .background(Color.yellow)
                    .foregroundColor(.black)
                    .cornerRadius(10)
                }
            }
        }
        .onAppear {
            cameraManager.startSession()
            if appState.isVoiceGuidanceEnabled {
                AccessibilityManager.shared.speak("Camera active. Point the device forward.")
            }
        }
        .onDisappear {
            cameraManager.stopSession()
            AccessibilityManager.shared.stopSpeaking()
        }
    }
    
    private func manualCaptureOverride() {
        AccessibilityManager.shared.successHaptic()
        if appState.isVoiceGuidanceEnabled {
            AccessibilityManager.shared.speak("Picture captured.")
        }
        print("Manual Capture Triggered")
        // Trigger capture logic here (Step 2)
    }
}

/// A wrapper to use AVCaptureVideoPreviewLayer in SwiftUI
struct CameraPreviewView: UIViewControllerRepresentable {
    let session: AVCaptureSession
    
    func makeUIViewController(context: Context) -> UIViewController {
        let viewController = UIViewController()
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        
        viewController.view.layer.addSublayer(previewLayer)
        
        // Store layer in view to resize it on layout subviews, though edgeIgnoringSafeArea usually handles it
        // A robust implementation would subclass UIView, but this works for the initial step.
        DispatchQueue.main.async {
            previewLayer.frame = viewController.view.bounds
        }
        
        return viewController
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        if let layer = uiViewController.view.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            layer.session = session
            layer.frame = uiViewController.view.bounds
        }
    }
}
