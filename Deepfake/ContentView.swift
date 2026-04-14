import SwiftUI

struct ContentView: View {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var detector = DeepfakeDetector()
    
    var body: some View {
        ZStack {
          
            CameraPreview(image: cameraManager.currentFrame)
                .onReceive(cameraManager.$currentFrame) { frame in
                    if let frame = frame {
                        detector.detect(in: frame)
                    }
                }
                .edgesIgnoringSafeArea(.all)
            
         
            GeometryReader { geometry in
                ForEach(detector.detections) { result in
                    let size = geometry.size
                    let rect = CGRect(
                        x: result.boundingBox.origin.x * size.width,
                        y: (1 - result.boundingBox.origin.y - result.boundingBox.height) * size.height,
                        width: result.boundingBox.width * size.width,
                        height: result.boundingBox.height * size.height
                    )
                    
                    Rectangle()
                        .stroke(Color.red, lineWidth: 2)
                        .frame(width: rect.width, height: rect.height)
                        .position(x: rect.midX, y: rect.midY)
                        .overlay(
                            Text("\(result.label): \(Int(result.confidence * 100))%")
                                .font(.caption)
                                .foregroundColor(.white)
                                .background(Color.red)
                                .position(x: rect.midX, y: rect.minY - 10),
                            alignment: .top
                        )
                }
            }
            
           
            VStack {
                Spacer()
                HStack {
                    VStack(alignment: .leading) {
                        Text("Deepfake Detection")
                            .font(.headline)
                        Text(detector.detections.isEmpty ? "No faces detected" : "Analyzing \(detector.detections.count) face(s)...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                    .padding()
                    
                    Spacer()
                }
            }
        }
        .frame(minWidth: 800, minHeight: 600)
        .onAppear {
            cameraManager.start()
        }
        .onDisappear {
            cameraManager.stop()
        }
    }
}

#Preview {
    ContentView()
}
