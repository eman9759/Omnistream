import HaishinKit
import Foundation
import CoreMedia

class StreamerManager {
    var rtmpConnection = RTMPConnection()
    var rtmpStream: RTMPStream?
    
    func connect(url: String, streamKey: String) {
        rtmpConnection.addEventListener(.status, selector: #selector(rtmpStatusHandler), observer: self)
        rtmpConnection.connect(url)
        rtmpStream = RTMPStream(connection: rtmpConnection)
        rtmpStream?.videoSettings = [.width: 1920, .height: 1080, .bitrate: 4000000]
        rtmpStream?.audioSettings = [.format: kAudioFormatMPEG4AAC, .channels: 2, .sampleRate: 44100, .bitrate: 128000]
        rtmpStream?.publish(streamKey)
    }
    
    func appendVideo(sampleBuffer: CMSampleBuffer) { rtmpStream?.appendSampleBuffer(sampleBuffer, withType: .video) }
    func appendAudio(sampleBuffer: CMSampleBuffer) { rtmpStream?.appendSampleBuffer(sampleBuffer, withType: .audio) }
    
    func disconnect() { rtmpStream?.close(); rtmpConnection.close() }
    
    @objc private func rtmpStatusHandler(_ notification: Notification) {}
}
