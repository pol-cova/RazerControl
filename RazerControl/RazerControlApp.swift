import SwiftUI

@main
struct RazerControlApp: App {
    @State private var controller = DeviceController()

    var body: some Scene {
        MenuBarExtra("RazerControl", systemImage: "cursorarrow") {
            MenuBarView()
                .environment(controller)
        }
    }

    init() {
        NSApp.setActivationPolicy(.accessory)
    }
}
