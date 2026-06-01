import SwiftUI
import ServiceManagement

struct MenuBarView: View {
    @Environment(DeviceController.self) private var controller
    @Environment(ButtonMapper.self) private var buttonMapper
    @State private var launchAtLogin = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            sectionDivider
            DPIView()
                .environment(controller)
            sectionDivider
            LightingView()
                .environment(controller)
            sectionDivider
            ButtonsView()
                .environment(buttonMapper)
            sectionDivider
            footer
        }
        .frame(width: 300)
        .onAppear {
            launchAtLogin = SMAppService.mainApp.status == .enabled
            buttonMapper.refreshAccessibility()
            if buttonMapper.accessibilityGranted {
                buttonMapper.start()
            }
        }
    }

    // MARK: — Header

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("DeathAdder V2")
                    .font(.headline)
                statusLine
            }
            Spacer()
            statusDot
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    @ViewBuilder
    private var statusLine: some View {
        if controller.isConnected {
            let fw = controller.firmware
            Text(fw.isEmpty ? "Connected" : "Connected · v\(fw)")
                .font(.caption)
                .foregroundStyle(.secondary)
        } else if controller.permissionDenied {
            VStack(alignment: .leading, spacing: 4) {
                Text("Input Monitoring required")
                    .font(.caption)
                    .foregroundStyle(.orange)
                Button("Open Privacy Settings…") {
                    NSWorkspace.shared.open(
                        URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!
                    )
                }
                .font(.caption)
                .buttonStyle(.plain)
                .foregroundStyle(.orange)
                reconnectButton
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text("Mouse not connected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                reconnectButton
            }
        }
    }

    private var statusDot: some View {
        Circle()
            .fill(controller.isConnected ? Color.green : Color.red)
            .frame(width: 8, height: 8)
    }

    private var reconnectButton: some View {
        Button("Reconnect") {
            controller.reconnect()
        }
        .buttonStyle(.bordered)
        .controlSize(.mini)
    }

    // MARK: — Footer

    private var footer: some View {
        VStack(spacing: 0) {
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
                        launchAtLogin = !enabled
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 7)

            Divider()

            Button("Quit RazerControl") {
                NSApplication.shared.terminate(nil)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
        }
    }

    // MARK: — Helpers

    private var sectionDivider: some View {
        Divider().padding(.horizontal, 0)
    }
}
