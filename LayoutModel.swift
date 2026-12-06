import SwiftUI

struct FeedLayout: Codable, Equatable {
    var x: CGFloat = 0.5
    var y: CGFloat = 0.5
    var scale: CGFloat = 0.3
    var rotation: Double = 0.0
}

class LayoutModel: ObservableObject {
    @Published var frontLayout: FeedLayout
    @Published var backLayout: FeedLayout
    
    @AppStorage("frontLayoutData") private var frontLayoutData: Data = Data()
    @AppStorage("backLayoutData") private var backLayoutData: Data = Data()
    
    init() {
        self.frontLayout = Self.decode(frontLayoutData) ?? FeedLayout(x: 0.25, y: 0.25, scale: 0.3)
        self.backLayout = Self.decode(backLayoutData) ?? FeedLayout(x: 0.75, y: 0.75, scale: 0.3)
    }
    
    func save() {
        frontLayoutData = Self.encode(frontLayout)
        backLayoutData = Self.encode(backLayout)
    }
    
    func reset() {
        frontLayout = FeedLayout(x: 0.25, y: 0.25, scale: 0.3)
        backLayout = FeedLayout(x: 0.75, y: 0.75, scale: 0.3)
        save()
    }
    
    static func encode(_ layout: FeedLayout) -> Data { (try? JSONEncoder().encode(layout)) ?? Data() }
    static func decode(_ data: Data) -> FeedLayout? { try? JSONDecoder().decode(FeedLayout.self, from: data) }
}
