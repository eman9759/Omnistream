import HaishinKit
import Foundation
import CoreMedia
import AVFoundation

class StreamerManager {
    var rtmpConnection = RTMPConnection()
    var rtmpStream: RTMPStream?
    
    func connect(url: String, streamKey: String) {
        // In 1.9.x, event listening is handled via the EventDispatcher protocol
        rtmpConnection.addEventListener(.status, selector: #selector(rtmpStatusHandler), observer: self)
        rtmpConnection.connect(url)
        
        rtmpStream = RTMPStream(connection: rtmpConnection)
        
        // HaishinKit 1.9.x uses strongly-typed settings structs
        var videoSettings = VideoCodecSettings()
        videoSettings.width = 1920
        videoSettings.height = 1080
        videoSettings.bitRate = 4000000
        rtmpStream?.videoSettings = videoSettings
        
        var audioSettings = AudioCodecSettings()
        audioSettings.bitRate = 128000
        rtmpStream?.audioSettings = audioSettings
        
        rtmpStream?.publish(streamKey)
    }
    
    // HaishinKit 1.9.x uses appendSampleBuffer with a specific media type
    func appendVideo(sampleBuffer: CMSampleBuffer) {
        rtmpStream?.appendSampleBuffer(sampleBuffer, withType: .video)
    }
    
    func appendAudio(sampleBuffer: CMSampleBuffer) {
        rtmpStream?.appendSampleBuffer(sampleBuffer, withType: .audio)
    }
    
    func disconnect() {
        rtmpStream?.close()
        rtmpConnection.close()
    }
    
    @objc private func rtmpStatusHandler(_ notification: Notification) {
        // Handle connection status changes
    }
}
