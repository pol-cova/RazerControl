import SwiftUI
import ServiceManagement

struct MenuBarView: View {
    @Environment(DeviceController.self) private var controller

    // Cached once on appear and after each toggle — avoids calling
    // SMAppService.mainApp.status on every SwiftUI render, which causes
    // repeated "Unable to obtain a task name port right" kernel warnings.
    @State private var launchAtLogin = false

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
        .onAppear {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Razer DeathAdder V2")
                    .font(.headline)
                if controller.isConnected {
                    if controller.firmware.isEmpty {
                        Text("Connected")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Firmware \(controller.firmware)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else if controller.permissionDenied {
                    Text("Enable Input Monitoring in System Settings → Privacy & Security")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                    reconnectButton
                } else {
                    Text("Mouse not found — plug in the DeathAdder V2")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    reconnectButton
                }
            }
            Spacer()
            Circle()
                .fill(controller.isConnected ? Color.green : Color.red)
                .frame(width: 8, height: 8)
                .padding(.top, 4)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private var reconnectButton: some View {
        Button("Reconnect") {
            controller.reconnect()
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .padding(.top, 2)
    }

    private var launchAtLoginToggle: some View {
        Toggle("Launch at Login", isOn: $launchAtLogin)
            .onChange(of: launchAtLogin) { _, enabled in
                do {
                    if enabled {
                        try SMAppService.mainApp.register()
                    } else {
                        try SMAppService.mainApp.unregister()
                    }
                } catch {
                    print("RazerControl: SMAppService error — \(error)")
                    // Roll back the toggle if the operation failed
                    launchAtLogin = !enabled
                }
            }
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
