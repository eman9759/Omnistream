import SwiftUI
import AVFoundation

struct ContentView: View {
    @ObservedObject var cameraManager: CameraManager
    @ObservedObject var layoutModel: LayoutModel
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()
                
                // Back Camera Feed
                CameraPreviewView(session: cameraManager.captureSession, position: .back)
                    .frame(width: 192, height: 108)
                    .scaleEffect(layoutModel.backLayout.scale)
                    .rotationEffect(.radians(layoutModel.backLayout.rotation))
                    .position(x: geometry.size.width * layoutModel.backLayout.x, 
                              y: geometry.size.height * layoutModel.backLayout.y)
                    .gesture(dragGesture(for: \.backLayout, in: geometry.size))
                    .simultaneousGesture(magnifyGesture(for: \.backLayout))
                    .simultaneousGesture(rotationGesture(for: \.backLayout))
                    .border(.white, width: 2)
                
                // Front Camera Feed
                CameraPreviewView(session: cameraManager.captureSession, position: .front)
                    .frame(width: 192, height: 108)
                    .scaleEffect(layoutModel.frontLayout.scale)
                    .rotationEffect(.radians(layoutModel.frontLayout.rotation))
                    .position(x: geometry.size.width * layoutModel.frontLayout.x, 
                              y: geometry.size.height * layoutModel.frontLayout.y)
                    .gesture(dragGesture(for: \.frontLayout, in: geometry.size))
                    .simultaneousGesture(magnifyGesture(for: \.frontLayout))
                    .simultaneousGesture(rotationGesture(for: \.frontLayout))
                    .border(.yellow, width: 2)
            }
            .overlay(alignment: .bottom) {
                HStack(spacing: 20) {
                    Button("Reset") { layoutModel.reset() }
                    Button("Save") { layoutModel.save() }
                    Button("Go Live") { /* Trigger Streamer */ }
                        .buttonStyle(.borderedProminent)
                }
                .padding()
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.bottom, 20)
            }
        }
    }
    
    private func dragGesture(for keyPath: WritableKeyPath<LayoutModel, FeedLayout>, in size: CGSize) -> some Gesture {
        DragGesture().onChanged { value in
            layoutModel[keyPath: keyPath].x = value.location.x / size.width
            layoutModel[keyPath: keyPath].y = value.location.y / size.height
        }
    }
    
    private func magnifyGesture(for keyPath: WritableKeyPath<LayoutModel, FeedLayout>) -> some Gesture {
        MagnificationGesture().onChanged { value in
            layoutModel[keyPath: keyPath].scale = max(0.1, min(1.0, value.magnitude * 0.3))
        }
    }
    
    private func rotationGesture(for keyPath: WritableKeyPath<LayoutModel, FeedLayout>) -> some Gesture {
        RotationGesture().onChanged { value in
            layoutModel[keyPath: keyPath].rotation = value.radians
        }
    }
}

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession
    let position: AVCaptureDevice.Position
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        if let previewLayer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            previewLayer.frame = uiView.bounds
        }
    }
}
