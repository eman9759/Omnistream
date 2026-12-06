import CoreImage
import CoreVideo
import Metal

class VideoCompositor {
    private let ciContext: CIContext
    private var pixelBufferPool: CVPixelBufferPool?
    private let outputWidth = 1920
    private let outputHeight = 1080
    
    init() {
        let device = MTLCreateSystemDefaultDevice()!
        ciContext = CIContext(mtlDevice: device, options: [.cacheIntermediates: false])
        setupPixelBufferPool()
    }
    
    private func setupPixelBufferPool() {
        let sourcePixelBufferAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: outputWidth,
            kCVPixelBufferHeightKey as String: outputHeight,
            kCVPixelBufferMetalCompatibilityKey as String: true
        ]
        CVPixelBufferPoolCreate(nil, nil, sourcePixelBufferAttributes as CFDictionary, &pixelBufferPool)
    }
    
    func composite(frontBuffer: CVPixelBuffer?, backBuffer: CVPixelBuffer?, layout: LayoutModel) -> CVPixelBuffer? {
        guard var destinationBuffer: CVPixelBuffer? = nil,
              CVPixelBufferPoolCreatePixelBuffer(nil, pixelBufferPool!, &destinationBuffer) == kCVReturnSuccess,
              let destBuffer = destinationBuffer else { return nil }
        
        var backImage = backBuffer.map { CIImage(cvPixelBuffer: $0) }.map { transform(image: $0, layout: layout.backLayout) }
        var frontImage = frontBuffer.map { CIImage(cvPixelBuffer: $0) }.map { transform(image: $0, layout: layout.frontLayout) }
        
        if let back = backImage {
            back.draw(in: CGRect(x: 0, y: 0, width: outputWidth, height: outputHeight), from: back.extent, operation: .copy, bounds: CGRect(x: 0, y: 0, width: outputWidth, height: outputHeight))
        }
        if let front = frontImage {
            front.draw(in: CGRect(x: 0, y: 0, width: outputWidth, height: outputHeight), from: front.extent, operation: .sourceOver, bounds: CGRect(x: 0, y: 0, width: outputWidth, height: outputHeight))
        }
        
        ciContext.render(backImage ?? frontImage ?? CIImage.empty(), to: destBuffer)
        return destBuffer
    }
    
    private func transform(image: CIImage, layout: FeedLayout) -> CIImage {
        let feedWidth = CGFloat(outputWidth) * layout.scale
        let feedHeight = CGFloat(outputHeight) * layout.scale
        let scaleX = feedWidth / image.extent.width
        let scaleY = feedHeight / image.extent.height
        var transform = CGAffineTransform(scaleX: scaleX, y: scaleY)
        
        let centerX = feedWidth / 2
        let centerY = feedHeight / 2
        transform = transform.translatedBy(x: centerX, y: centerY)
        transform = transform.rotated(by: CGFloat(layout.rotation))
        transform = transform.translatedBy(x: -centerX, y: -centerY)
        
        let finalX = CGFloat(outputWidth) * layout.x - centerX
        let finalY = CGFloat(outputHeight) * layout.y - centerY
        transform = transform.translatedBy(x: finalX, y: finalY)
        
        return image.transformed(by: transform)
    }
}
