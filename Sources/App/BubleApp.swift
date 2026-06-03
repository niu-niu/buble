import SwiftUI

@main
struct BubleApp: App {
    init() {
        // Warm up haptics and audio on launch
        _ = HapticManager.shared
        _ = AudioManager.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
