import Foundation
import Vision
import CoreMotion
import CoreMedia

protocol MLVisionManagerDelegate: AnyObject {
    func visionManager(_ manager: MLVisionManager, didCalculateScore score: FrameQualityScore)
}

class MLVisionManager {
    static let shared = MLVisionManager()
    weak var delegate: MLVisionManagerDelegate?
    
    private let motionManager = CMMotionManager()
    private var isDeviceLevel = true
    private var isProcessingFrame = false
    
    private init() {
        startMotionTracking()
    }
    
    private func startMotionTracking() {
        guard motionManager.isAccelerometerAvailable else { return }
        motionManager.accelerometerUpdateInterval = 0.2
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, error in
            guard let data = data else { return }
            let tiltThreshold = 0.2
            self?.isDeviceLevel = abs(data.acceleration.x) < tiltThreshold
        }
    }
    
    func processFrame(_ sampleBuffer: CMSampleBuffer) {
        guard !isProcessingFrame else { return }
        isProcessingFrame = true
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            isProcessingFrame = false
            return
        }
        
        let requestHandler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        
        let faceQualityRequest = VNDetectFaceCaptureQualityRequest { [weak self] request, error in
            guard let self = self else { return }
            defer { self.isProcessingFrame = false }
            
            guard let results = request.results as? [VNFaceObservation], !results.isEmpty else {
                let emptyScore = FrameQualityScore(faceCaptureQuality: 0.0, isLevel: self.isDeviceLevel, facesDetected: 0, faceCenterX: 0.5, faceCenterY: 0.5, faceSize: 0.0)
                DispatchQueue.main.async { self.delegate?.visionManager(self, didCalculateScore: emptyScore) }
                return
            }
            
            var totalQuality: Float = 0.0
            var validFaceCount = 0
            
            // For spatial audio, we track the largest/most prominent face.
            var primaryFace: VNFaceObservation? = nil
            var maxArea: CGFloat = 0.0
            
            for observation in results {
                if let quality = observation.faceCaptureQuality {
                    totalQuality += quality
                    validFaceCount += 1
                }
                
                let area = observation.boundingBox.width * observation.boundingBox.height
                if area > maxArea {
                    maxArea = area
                    primaryFace = observation
                }
            }
            
            let averageQuality = validFaceCount > 0 ? (totalQuality / Float(validFaceCount)) : 0.0
            
            // Extract spatial coordinates
            let centerX = primaryFace?.boundingBox.midX ?? 0.5
            let centerY = primaryFace?.boundingBox.midY ?? 0.5
            
            let score = FrameQualityScore(faceCaptureQuality: averageQuality,
                                          isLevel: self.isDeviceLevel,
                                          facesDetected: validFaceCount,
                                          faceCenterX: centerX,
                                          faceCenterY: centerY,
                                          faceSize: maxArea)
            
            DispatchQueue.main.async { self.delegate?.visionManager(self, didCalculateScore: score) }
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            do { try requestHandler.perform([faceQualityRequest]) }
            catch { self.isProcessingFrame = false }
        }
    }
}
