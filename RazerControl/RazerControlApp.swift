import SwiftUI

@main
struct RazerControlApp: App {
    var body: some Scene {
        MenuBarExtra("RazerControl", systemImage: "cursorarrow") {
            MenuBarView()
        }
    }

    init() {
        NSApp.setActivationPolicy(.accessory)
    }
}
