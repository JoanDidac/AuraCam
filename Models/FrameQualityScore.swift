import Foundation

/// Represents the calculated quality and spatial position of a single camera frame based on ML analysis.
struct FrameQualityScore {
    /// Score from 0.0 to 1.0. Averaged if multiple faces are detected.
    let faceCaptureQuality: Float
    
    /// True if the device accelerometer indicates it is held level to the horizon.
    let isLevel: Bool
    
    /// The number of faces detected in the frame.
    let facesDetected: Int
    
    // MARK: - Spatial Positional Data (Normalized 0.0 to 1.0)
    // 0.5 is perfectly centered. (0,0) is bottom-left.
    
    /// The horizontal center of the primary face.
    let faceCenterX: CGFloat
    
    /// The vertical center of the primary face.
    let faceCenterY: CGFloat
    
    /// The relative area of the face in the frame (used to estimate distance).
    let faceSize: CGFloat
    
    /// A computed overall score combining all metrics.
    var overallScore: Float {
        guard facesDetected > 0 else { return 0.0 }
        
        var score = faceCaptureQuality
        if !isLevel { score *= 0.9 }
        
        // Slightly penalize if the face is completely off-center (outside the 0.3 - 0.7 box)
        if faceCenterX < 0.3 || faceCenterX > 0.7 || faceCenterY < 0.3 || faceCenterY > 0.7 {
            score *= 0.8
        }
        
        return score
    }
}
