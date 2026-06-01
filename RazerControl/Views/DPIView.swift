import SwiftUI

// Sentinel value for the Picker when the current DPI is between presets.
// Must not collide with any valid DPI (100–20000).
private let noPreset = -1
private let dpiPresets = [400, 800, 1600, 3200]

struct DPIView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 8) {

            // Label + live readout
            HStack(alignment: .firstTextBaseline) {
                Text("DPI")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(c.dpi)")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }

            // Segmented preset picker — native macOS horizontal control.
            // When the slider is used to pick a non-preset value, no segment
            // is highlighted (selection == noPreset, matching no tag).
            Picker("", selection: presetBinding(dpi: $c.dpi)) {
                ForEach(dpiPresets, id: \.self) { p in
                    Text(p < 1000 ? "\(p)" : "\(p / 1000)K").tag(p)
                }
            }
            .pickerStyle(.segmented)

            // Slider for fine-grained control between presets
            Slider(
                value: Binding(
                    get: { Double(c.dpi) },
                    set: { c.dpi = Int($0) }
                ),
                in: 100...20000,
                step: 50,
                onEditingChanged: { editing in
                    if !editing { controller.applyDPI() }
                }
            )
            .tint(.accentColor)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func presetBinding(dpi: Binding<Int>) -> Binding<Int> {
        Binding(
            get: { dpiPresets.contains(dpi.wrappedValue) ? dpi.wrappedValue : noPreset },
            set: { newValue in
                guard newValue != noPreset else { return }
                dpi.wrappedValue = newValue
                controller.applyDPI()
            }
        )
    }
}
