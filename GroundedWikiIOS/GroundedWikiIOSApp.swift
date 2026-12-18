import SwiftUI

@main
struct GroundedWikiIOSApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var chatStore = ChatStore()
    private let engine = OnDeviceZimEngine()

    var body: some Scene {
        WindowGroup {
            RootView(settings: settings, chatStore: chatStore, engine: engine)
        }
    }
}
