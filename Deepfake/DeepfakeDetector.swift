import Vision
import CoreML
import CoreImage
import SwiftUI
import Combine

struct DetectionResult: Identifiable {
    let id = UUID()
    let boundingBox: CGRect
    let label: String
    let confidence: Float
}

class DeepfakeDetector: ObservableObject {
    @Published var detections: [DetectionResult] = []
    
    private var requests: [VNRequest] = []
    
    init() {
        setupVision()
    }
    
    private func setupVision() {
       
        let faceRequest = VNDetectFaceRectanglesRequest { [weak self] request, error in
            self?.processFaceDetections(request)
        }
        
        self.requests = [faceRequest]
    }
    
    func detect(in image: CGImage) {
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        do {
            try handler.perform(self.requests)
        } catch {
            print("Failed to perform detection: \(error)")
        }
    }
    
    private func processFaceDetections(_ request: VNRequest) {
        guard let results = request.results as? [VNFaceObservation] else { return }
        
        DispatchQueue.main.async {
            self.detections = results.map { observation in
                
                DetectionResult(
                    boundingBox: observation.boundingBox,
                    label: "Face Detected", 
                    confidence: 1.0
                )
            }
        }
    }
}
