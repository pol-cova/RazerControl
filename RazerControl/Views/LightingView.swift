import SwiftUI
import RazerKit

private let palette: [Color] = [
    Color(deviceRGBHex: "FF0000"), Color(deviceRGBHex: "FF6A00"),
    Color(deviceRGBHex: "FFD500"), Color(deviceRGBHex: "00FF00"),
    Color(deviceRGBHex: "00E5FF"), Color(deviceRGBHex: "0066FF"),
    Color(deviceRGBHex: "9D00FF"), Color(deviceRGBHex: "FF00AA"),
    Color(deviceRGBHex: "FFFFFF"),
]

struct LightingView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Lighting",
                systemImage: "paintpalette",
                trailing: AnyView(syncToggle)
            )

            zoneEditor(
                label: "Logo",
                effect: c.logoEffect,
                color: c.logoColor,
                zone: .logo
            )

            if !controller.syncZones {
                Divider().opacity(0.4)
                zoneEditor(
                    label: "Scroll Wheel",
                    effect: c.scrollEffect,
                    color: c.scrollColor,
                    zone: .scroll
                )
            }
        }
        .padding(.horizontal, UI.hPad)
        .padding(.vertical, UI.vPad)
    }

    private var syncToggle: some View {
        Toggle(isOn: Binding(
            get: { controller.syncZones },
            set: { controller.setSync($0) }
        )) {
            Label("Sync", systemImage: "link")
                .font(.caption2)
        }
        .toggleStyle(.button)
        .controlSize(.mini)
    }

    @ViewBuilder
    private func zoneEditor(
        label: String,
        effect: EffectKind,
        color: Color,
        zone: RGBZone
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Circle()
                    .fill(effect == .off ? Color.gray.opacity(0.4) : color)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(.white.opacity(0.2), lineWidth: 0.5))
                Text(controller.syncZones ? "Both Zones" : label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Effect picker
            effectPicker(current: effect, zone: zone)

            // Palette — only when the effect uses a color
            if effect.needsColor {
                paletteRow(current: color, zone: zone)
            }
        }
    }

    private func effectPicker(current: EffectKind, zone: RGBZone) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(EffectKind.allCases.enumerated()), id: \.element) { index, kind in
                let isActive = current == kind
                let isFirst = index == 0
                let isLast = index == EffectKind.allCases.count - 1
                Button {
                    controller.setEffect(kind, zone: zone)
                } label: {
                    Text(kind.label)
                        .font(.caption)
                        .fontWeight(isActive ? .semibold : .regular)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .background(isActive ? Color.accentColor : Color.primary.opacity(0.06))
                        .foregroundStyle(isActive ? .white : .primary)
                        .overlay(alignment: .trailing) {
                            if !isLast {
                                Rectangle().fill(Color.primary.opacity(0.1)).frame(width: 0.5)
                            }
                        }
                }
                .buttonStyle(.plain)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius:     isFirst ? UI.corner : 0,
                        bottomLeadingRadius:  isFirst ? UI.corner : 0,
                        bottomTrailingRadius: isLast  ? UI.corner : 0,
                        topTrailingRadius:    isLast  ? UI.corner : 0
                    )
                )
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: UI.corner)
                .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
        )
    }

    private func paletteRow(current: Color, zone: RGBZone) -> some View {
        let selectedHex = current.deviceRGBHex
        return HStack(spacing: 7) {
            ForEach(palette, id: \.deviceRGBHex) { swatch in
                let isSelected = swatch.deviceRGBHex == selectedHex
                Circle()
                    .fill(swatch)
                    .frame(width: 20, height: 20)
                    .overlay(Circle().stroke(Color.primary.opacity(0.15), lineWidth: 0.5))
                    .overlay(
                        Circle()
                            .stroke(Color.primary, lineWidth: isSelected ? 2 : 0)
                            .padding(-2)
                    )
                    .contentShape(Circle())
                    .onTapGesture { controller.setColor(swatch, zone: zone) }
            }
        }
    }
}
