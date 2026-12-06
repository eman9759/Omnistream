import AVFoundation
import Photos

class RecorderManager {
    private var assetWriter: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?
    private var pixelBufferAdaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var startTime: CMTime?
    
    func startRecording() {
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("OmniStream_\(UUID().uuidString).mp4")
        do {
            assetWriter = try AVAssetWriter(outputURL: tempURL, fileType: .mp4)
            videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 1920, AVVideoHeightKey: 1080])
            videoInput?.expectsMediaDataInRealTime = true
            pixelBufferAdaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: videoInput!, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: 1920, kCVPixelBufferHeightKey as String: 1080])
            audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVNumberOfChannelsKey: 2, AVSampleRateKey: 44100, AVEncoderBitRateKey: 128000])
            audioInput?.expectsMediaDataInRealTime = true
            
            if let v = videoInput, assetWriter?.canAdd(v) == true { assetWriter?.add(v) }
            if let a = audioInput, assetWriter?.canAdd(a) == true { assetWriter?.add(a) }
            assetWriter?.startWriting()
            assetWriter?.startSession(atSourceTime: .zero)
            startTime = CMTime.zero
        } catch { print("Recorder error: \(error)") }
    }
    
    func appendVideo(pixelBuffer: CVPixelBuffer, presentationTime: CMTime) {
        if startTime == nil { startTime = presentationTime }
        pixelBufferAdaptor?.append(pixelBuffer, withPresentationTime: CMTimeSubtract(presentationTime, startTime!))
    }
    
    func appendAudio(sampleBuffer: CMSampleBuffer) { audioInput?.append(sampleBuffer) }
    
    func stopRecording() {
        videoInput?.markAsFinished()
        audioInput?.markAsFinished()
        assetWriter?.finishWriting { [weak self] in
            guard let self = self, let url = self.assetWriter?.outputURL else { return }
            PHPhotoLibrary.requestAuthorization { status in
                if status == .authorized {
                    PHPhotoLibrary.shared().performChanges({ PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url) }) { _, _ in try? FileManager.default.removeItem(at: url) }
                }
            }
        }
    }
}
