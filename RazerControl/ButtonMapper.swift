import AppKit
import CoreGraphics

/// Remaps extra mouse buttons in software using a CGEventTap.
///
/// This is independent of the Razer HID protocol — it intercepts the
/// button events macOS receives and rewrites them. Works for any mouse,
/// only while the app is running, and requires Accessibility permission
/// (to suppress and synthesize events).
@Observable
final class ButtonMapper {

    /// Whether the event tap is currently installed and active.
    private(set) var isRunning = false

    /// Accessibility permission status (required to modify events).
    private(set) var accessibilityGranted = false

    /// Live debug readout: the CGEvent buttonNumber of the last "other" button pressed.
    /// Used during bring-up to learn which numbers the physical side buttons map to.
    var lastButtonNumber: Int?

    // Stored outside actor isolation so the C event-tap callback can touch them.
    nonisolated(unsafe) private var eventTap: CFMachPort?
    nonisolated(unsafe) private var runLoopSource: CFRunLoopSource?

    init() {
        accessibilityGranted = AXIsProcessTrusted()
    }

    /// Re-check Accessibility status (call when the popover appears).
    func refreshAccessibility() {
        accessibilityGranted = AXIsProcessTrusted()
    }

    /// Prompt the user to grant Accessibility permission. Opens the system dialog
    /// the first time; afterward the app appears in System Settings → Accessibility.
    func requestAccessibility() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let granted = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
        accessibilityGranted = granted
    }

    /// Install the event tap. Requires Accessibility permission.
    func start() {
        guard eventTap == nil else { return }
        guard AXIsProcessTrusted() else {
            print("ButtonMapper: Accessibility not granted — cannot install tap")
            accessibilityGranted = false
            return
        }

        let mask = (1 << CGEventType.otherMouseDown.rawValue)
                 | (1 << CGEventType.otherMouseUp.rawValue)

        let callback: CGEventTapCallBack = { _, type, event, refcon in
            guard let refcon else { return Unmanaged.passUnretained(event) }
            let mapper = Unmanaged<ButtonMapper>.fromOpaque(refcon).takeUnretainedValue()
            return mapper.handle(type: type, event: event)
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(mask),
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            print("ButtonMapper: CGEvent.tapCreate failed")
            return
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        eventTap = tap
        runLoopSource = source
        isRunning = true
        print("ButtonMapper: event tap installed")
    }

    func stop() {
        if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: false) }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
        isRunning = false
    }

    // MARK: — Event handling (runs on the main run loop, but isolation-free for the C callback)

    nonisolated private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        // The system disables the tap if our callback is too slow or on user input
        // during certain states — re-enable it immediately.
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        }

        let buttonNumber = Int(event.getIntegerValueField(.mouseEventButtonNumber))

        if type == .otherMouseDown {
            print("ButtonMapper: otherMouseDown buttonNumber=\(buttonNumber)")
            Task { @MainActor in self.lastButtonNumber = buttonNumber }
        }

        // Slice 1: passthrough — observe only, no remapping yet.
        return Unmanaged.passUnretained(event)
    }
}
