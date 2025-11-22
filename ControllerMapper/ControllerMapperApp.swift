import SwiftUI

@main
struct ControllerMapperApp: App {
    let reader = GamepadMonitor()
    init() {
        // Prompt user to grant Accessibility control if not already allowed
        let options =
            [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
            as CFDictionary
        if !AXIsProcessTrustedWithOptions(options) {
            print("AXIsProcessTrustedWithOptions: prompt shown")
        } else {
            print("AXIsProcessTrustedWithOptions: already trusted")
        }
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
