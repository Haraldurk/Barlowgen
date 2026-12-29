import SwiftUI

@main
struct BarlowgenApp: App {
    init() {
        MIDIEngine.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
