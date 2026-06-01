import SwiftUI

@main
struct RazerControlApp: App {
    @State private var controller = DeviceController()
    @State private var buttonMapper = ButtonMapper()

    var body: some Scene {
        MenuBarExtra("RazerControl", systemImage: "cursorarrow") {
            MenuBarView()
                .environment(controller)
                .environment(buttonMapper)
        }
        .menuBarExtraStyle(.window)
    }


}
