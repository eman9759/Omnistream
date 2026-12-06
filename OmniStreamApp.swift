import SwiftUI

@main
struct OmniStreamApp: App {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var layoutModel = LayoutModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView(cameraManager: cameraManager, layoutModel: layoutModel)
                .onAppear {
                    cameraManager.setupSession()
                }
        }
    }
}
