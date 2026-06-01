import SwiftUI
import ServiceManagement

struct MenuBarView: View {
    @Environment(DeviceController.self) private var controller
    @Environment(ButtonMapper.self) private var buttonMapper
    @State private var launchAtLogin = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            DPIView().environment(controller)
            Divider()
            LightingView().environment(controller)
            Divider()
            ButtonsView().environment(buttonMapper)
            Divider()
            footer
        }
        .frame(width: UI.popoverWidth)
        // Report a stable ideal height to the AppKit hosting view so toggling
        // Sync / effect (which add/remove rows) doesn't trigger re-entrant
        // layout ("layoutSubtreeIfNeeded while already laying out").
        .fixedSize(horizontal: false, vertical: true)
        .animation(nil, value: controller.syncZones)
        .animation(nil, value: controller.logoEffect)
        .animation(nil, value: controller.scrollEffect)
        .onAppear {
            launchAtLogin = SMAppService.mainApp.status == .enabled
            buttonMapper.refreshAccessibility()
            if buttonMapper.accessibilityGranted { buttonMapper.start() }
        }
    }

    // MARK: — Header

    private var header: some View {
        HStack(spacing: 11) {
            Image(systemName: "computermouse.fill")
                .font(.title2)
                .foregroundStyle(controller.isConnected ? .primary : .secondary)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text("DeathAdder V2")
                    .font(.headline)
                statusLine
            }
            Spacer()
            statusDot
        }
        .padding(.horizontal, UI.hPad)
        .padding(.vertical, UI.vPad)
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
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    Button("Open Settings…") {
                        NSWorkspace.shared.open(
                            URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!
                        )
                    }
                    .controlSize(.mini)
                    Button("Reconnect") { controller.reconnect() }
                        .controlSize(.mini)
                }
            }
        } else {
            HStack(spacing: 6) {
                Text("Not connected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Reconnect") { controller.reconnect() }
                    .controlSize(.mini)
            }
        }
    }

    private var statusDot: some View {
        Circle()
            .fill(controller.isConnected ? Color.green : Color.red)
            .frame(width: 8, height: 8)
            .shadow(color: (controller.isConnected ? Color.green : Color.red).opacity(0.6),
                    radius: 3)
    }

    // MARK: — Footer

    private var footer: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $launchAtLogin) {
                Label("Launch at Login", systemImage: "power")
                    .font(.callout)
            }
            .toggleStyle(.switch)
            .controlSize(.mini)
            .onChange(of: launchAtLogin) { _, enabled in
                do {
                    if enabled { try SMAppService.mainApp.register() }
                    else { try SMAppService.mainApp.unregister() }
                } catch {
                    print("RazerControl: SMAppService error — \(error)")
                    launchAtLogin = !enabled
                }
            }
            .padding(.horizontal, UI.hPad)
            .padding(.vertical, 8)

            Divider()

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Label("Quit RazerControl", systemImage: "xmark.circle")
                    .font(.callout)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, UI.hPad)
            .padding(.vertical, 8)
        }
    }
}
