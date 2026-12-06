import AVFoundation
import CoreMedia

protocol CameraManagerDelegate: AnyObject {
    func didOutputVideoSampleBuffer(_ sampleBuffer: CMSampleBuffer, isFront: Bool)
    func didOutputAudioSampleBuffer(_ sampleBuffer: CMSampleBuffer)
}

class CameraManager: NSObject, ObservableObject {
    weak var delegate: CameraManagerDelegate?
    
    private let session = AVCaptureMultiCamSession()
    private let videoQueue = DispatchQueue(label: "com.omnistream.videoQueue")
    private let audioQueue = DispatchQueue(label: "com.omnistream.audioQueue")
    
    private var frontVideoOutput: AVCaptureVideoDataOutput?
    private var backVideoOutput: AVCaptureVideoDataOutput?
    private var audioOutput: AVCaptureAudioDataOutput?
    
    var isMultiCamSupported: Bool { AVCaptureMultiCamSession.isMultiCamSupported }
    var captureSession: AVCaptureSession { session }
    
    func setupSession() {
        session.beginConfiguration()
        session.sessionPreset = .high
        
        if isMultiCamSupported {
            addVideoInput(position: .front)
            addVideoInput(position: .back)
        } else {
            addVideoInput(position: .back)
        }
        
        frontVideoOutput = addVideoOutput(isFront: true)
        backVideoOutput = addVideoOutput(isFront: false)
        addAudioInput()
        
        audioOutput = AVCaptureAudioDataOutput()
        if let audioOutput = audioOutput, session.canAddOutput(audioOutput) {
            session.addOutput(audioOutput)
            audioOutput.setSampleBufferDelegate(self, queue: audioQueue)
        }
        
        session.commitConfiguration()
        session.startRunning()
    }
    
    private func addVideoInput(position: AVCaptureDevice.Position) {
        let deviceType: AVCaptureDevice.DeviceType = position == .front ? .builtInTrueDepthCamera : .builtInWideAngleCamera
        let discoverySession = AVCaptureDevice.DiscoverySession(deviceTypes: [deviceType, .builtInDualWideCamera, .builtInWideAngleCamera], mediaType: .video, position: position)
        guard let device = discoverySession.devices.first else { return }
        guard let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input) else { return }
        session.addInput(input)
    }
    
    private func addVideoOutput(isFront: Bool) -> AVCaptureVideoDataOutput {
        let output = AVCaptureVideoDataOutput()
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.alwaysDiscardsLateVideoFrames = true
        if session.canAddOutput(output) {
            session.addOutput(output)
            output.setSampleBufferDelegate(self, queue: videoQueue)
        }
        return output
    }
    
    private func addAudioInput() {
        guard let audioDevice = AVCaptureDevice.default(for: .audio),
              let audioInput = try? AVCaptureDeviceInput(device: audioDevice),
              session.canAddInput(audioInput) else { return }
        session.addInput(audioInput)
    }
}

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate, AVCaptureAudioDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        if output is AVCaptureAudioDataOutput {
            delegate?.didOutputAudioSampleBuffer(sampleBuffer)
        } else if let videoOutput = output as? AVCaptureVideoDataOutput {
            let isFront = (videoOutput == frontVideoOutput)
            delegate?.didOutputVideoSampleBuffer(sampleBuffer, isFront: isFront)
        }
    }
}
