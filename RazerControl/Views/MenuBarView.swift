import SwiftUI
import ServiceManagement

struct MenuBarView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            DPIView()
                .environment(controller)
            Divider()
            LightingView()
                .environment(controller)
            Divider()
            launchAtLoginToggle
            quitButton
        }
        .frame(width: 280)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Razer DeathAdder V2")
                    .font(.headline)
                if controller.isConnected {
                    Text("Firmware \(controller.firmware)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if controller.permissionDenied {
                    Text("Permission denied — enable in System Settings → Privacy → Input Monitoring")
                        .font(.caption)
                        .foregroundStyle(.orange)
                } else {
                    Text("Mouse not found — plug in the DeathAdder V2")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Circle()
                .fill(controller.isConnected ? Color.green : Color.red)
                .frame(width: 8, height: 8)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private var launchAtLoginToggle: some View {
        Toggle("Launch at Login", isOn: Binding(
            get: { SMAppService.mainApp.status == .enabled },
            set: { enabled in
                do {
                    if enabled {
                        try SMAppService.mainApp.register()
                    } else {
                        try SMAppService.mainApp.unregister()
                    }
                } catch {
                    print("RazerControl: SMAppService error — \(error)")
                }
            }
        ))
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var quitButton: some View {
        Button("Quit RazerControl") {
            NSApplication.shared.terminate(nil)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }
}
