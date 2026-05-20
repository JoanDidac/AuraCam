import Foundation
import AVFoundation
import Combine
import UIKit

class CameraManager: NSObject, ObservableObject {
    @Published var permissionGranted = false
    @Published var latestScore: FrameQualityScore? // For UI debugging if needed
    
    let captureSession = AVCaptureSession()
    private var videoDeviceInput: AVCaptureDeviceInput?
    private let videoDataOutput = AVCaptureVideoDataOutput()
    private let photoOutput = AVCapturePhotoOutput() // Added for capturing high-res photos
    
    private let videoDataOutputQueue = DispatchQueue(label: "VideoDataOutputQueue", qos: .userInitiated)
    
    // Auto-capture properties
    private let captureThreshold: Float = 0.80 // Tweakable threshold
    private var isCapturing = false
    private var lastCaptureTime: Date = Date.distantPast
    private let captureCooldown: TimeInterval = 3.0 // 3 seconds between auto-captures
    
    override init() {
        super.init()
        checkPermissions()
        MLVisionManager.shared.delegate = self
    }
    
    func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            self.permissionGranted = true
            self.setupSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.permissionGranted = granted
                    if granted {
                        self?.setupSession()
                    }
                }
            }
        default:
            self.permissionGranted = false
        }
    }
    
    private func setupSession() {
        guard permissionGranted else { return }
        
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .hd1920x1080
        
        // 1. Setup Input
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let deviceInput = try? AVCaptureDeviceInput(device: videoDevice),
              captureSession.canAddInput(deviceInput) else {
            print("Failed to setup camera input.")
            captureSession.commitConfiguration()
            return
        }
        self.videoDeviceInput = deviceInput
        captureSession.addInput(deviceInput)
        
        // 2. Setup Video Data Output (for ML buffering)
        if captureSession.canAddOutput(videoDataOutput) {
            captureSession.addOutput(videoDataOutput)
            videoDataOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)]
            videoDataOutput.setSampleBufferDelegate(self, queue: videoDataOutputQueue)
            videoDataOutput.alwaysDiscardsLateVideoFrames = true 
        } else {
            print("Failed to add video data output.")
            captureSession.commitConfiguration()
            return
        }
        
        // 3. Setup Photo Output (for actual picture taking)
        if captureSession.canAddOutput(photoOutput) {
            captureSession.addOutput(photoOutput)
            photoOutput.isHighResolutionCaptureEnabled = true
        }
        
        // 4. Configure connection orientation
        if let connection = videoDataOutput.connection(with: .video), connection.isVideoOrientationSupported {
            connection.videoOrientation = .portrait
        }
        
        captureSession.commitConfiguration()
    }
    
    func startSession() {
        if !captureSession.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                self.captureSession.startRunning()
            }
        }
    }
    
    func stopSession() {
        if captureSession.isRunning {
            captureSession.stopRunning()
        }
    }
    
    func capturePhoto() {
        guard !isCapturing else { return }
        isCapturing = true
        lastCaptureTime = Date()
        
        // Feedback
        DispatchQueue.main.async {
            AccessibilityManager.shared.successHaptic()
            AccessibilityManager.shared.speak("Perfect, capturing now.")
        }
        
        let settings = AVCapturePhotoSettings()
        settings.isHighResolutionPhotoEnabled = true
        // Flash can be configured here if desired
        settings.flashMode = .auto
        
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // Feed the raw frame into our ML engine
        MLVisionManager.shared.processFrame(sampleBuffer)
    }
}

// MARK: - MLVisionManagerDelegate
extension CameraManager: MLVisionManagerDelegate {
    func visionManager(_ manager: MLVisionManager, didCalculateScore score: FrameQualityScore) {
        self.latestScore = score
        
        // Step 3: Trigger Spatial Audio and Haptic Guidance
        let isVoiceGuided = UserDefaults.standard.bool(forKey: "isVoiceGuidanceEnabled")
        if isVoiceGuided && !isCapturing {
            AccessibilityManager.shared.provideSpatialGuidance(
                centerX: score.faceCenterX,
                centerY: score.faceCenterY,
                isLevel: score.isLevel,
                facesCount: score.facesDetected
            )
        }
        
        guard score.facesDetected > 0 else { return }
        guard !isCapturing else { return }
        guard Date().timeIntervalSince(lastCaptureTime) > captureCooldown else { return }
        
        if score.overallScore >= captureThreshold {
            print("Peak Score Reached: \(score.overallScore). Auto-capturing!")
            capturePhoto()
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension CameraManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        defer { self.isCapturing = false }
        
        if let error = error {
            print("Error capturing photo: \(error.localizedDescription)")
            AccessibilityManager.shared.speak("Capture failed. Try again.")
            return
        }
        
        guard let imageData = photo.fileDataRepresentation() else { return }
        
        // Step 4: Save to native Photos Album
        PhotoLibraryManager.shared.savePhoto(imageData: imageData)
        print("Successfully captured photo data (\(imageData.count) bytes).")
        
        DispatchQueue.main.async {
            AccessibilityManager.shared.speak("Photo saved.")
        }
    }
}
