import AppKit
import CoreGraphics

/// An action a remapped mouse button can perform.
enum MouseAction: String, CaseIterable, Identifiable, Codable {
    case passthrough      // leave the button's normal behavior alone
    case leftClick
    case rightClick
    case middleClick
    case copy             // ⌘C
    case paste            // ⌘V
    case missionControl   // ⌃↑
    case disabled         // swallow the press, do nothing

    var id: String { rawValue }

    var label: String {
        switch self {
        case .passthrough:    return "Default"
        case .leftClick:      return "Left Click"
        case .rightClick:     return "Right Click"
        case .middleClick:    return "Middle Click"
        case .copy:           return "Copy (⌘C)"
        case .paste:          return "Paste (⌘V)"
        case .missionControl: return "Mission Control"
        case .disabled:       return "Disabled"
        }
    }
}

/// Remaps extra mouse buttons in software using a CGEventTap.
///
/// Independent of the Razer HID protocol — it intercepts the button events
/// macOS receives and rewrites them. Works for any mouse, only while the app
/// runs, and requires Accessibility permission (to suppress/synthesize events).
///
/// Button numbers (confirmed on DeathAdder V2):
///   #4 = side button near the wheel (forward)
///   #3 = side button near the back
@Observable
final class ButtonMapper {

    private(set) var isRunning = false
    private(set) var accessibilityGranted = false

    /// Live debug readout: buttonNumber of the last "other" button pressed.
    var lastButtonNumber: Int?

    var forwardAction: MouseAction = .passthrough {
        didSet { forwardRaw = forwardAction; save() }
    }
    var backAction: MouseAction = .passthrough {
        didSet { backRaw = backAction; save() }
    }

    // Nonisolated snapshots so the C event-tap callback can read without
    // crossing actor isolation.
    nonisolated(unsafe) private var forwardRaw: MouseAction = .passthrough
    nonisolated(unsafe) private var backRaw: MouseAction = .passthrough
    nonisolated(unsafe) private var eventTap: CFMachPort?
    nonisolated(unsafe) private var runLoopSource: CFRunLoopSource?

    private let eventSource = CGEventSource(stateID: .hidSystemState)

    init() {
        accessibilityGranted = AXIsProcessTrusted()
        load()
    }

    // MARK: — Permission

    func refreshAccessibility() {
        accessibilityGranted = AXIsProcessTrusted()
    }

    func requestAccessibility() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        accessibilityGranted = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    // MARK: — Tap lifecycle

    func start() {
        guard eventTap == nil, AXIsProcessTrusted() else { return }

        let mask = (1 << CGEventType.otherMouseDown.rawValue)
                 | (1 << CGEventType.otherMouseUp.rawValue)

        let callback: CGEventTapCallBack = { _, type, event, refcon in
            guard let refcon else { return Unmanaged.passUnretained(event) }
            return Unmanaged<ButtonMapper>.fromOpaque(refcon)
                .takeUnretainedValue()
                .handle(type: type, event: event)
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(mask),
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            print("ButtonMapper: tapCreate failed")
            return
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        eventTap = tap
        runLoopSource = source
        isRunning = true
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

    // MARK: — Event handling (nonisolated: runs in the C callback)

    nonisolated private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        }

        let buttonNumber = Int(event.getIntegerValueField(.mouseEventButtonNumber))

        if type == .otherMouseDown {
            Task { @MainActor in self.lastButtonNumber = buttonNumber }
        }

        // Which action is bound to this button?
        let action: MouseAction
        switch buttonNumber {
        case 4: action = forwardRaw
        case 3: action = backRaw
        default: return Unmanaged.passUnretained(event)   // not a button we manage
        }

        guard action != .passthrough else {
            return Unmanaged.passUnretained(event)         // leave it alone
        }

        // Mapped button: suppress the original. Fire the action on press only.
        if type == .otherMouseDown {
            let loc = event.location
            perform(action, at: loc)
        }
        return nil   // swallow both down and up of the original event
    }

    nonisolated private func perform(_ action: MouseAction, at loc: CGPoint) {
        switch action {
        case .leftClick:   postMouseClick(.left,  at: loc)
        case .rightClick:  postMouseClick(.right, at: loc)
        case .middleClick: postMouseClick(.center, at: loc)
        case .copy:           postKey(0x08, flags: .maskCommand)   // C
        case .paste:          postKey(0x09, flags: .maskCommand)   // V
        case .missionControl: postKey(0x7E, flags: .maskControl)   // Up arrow
        case .disabled, .passthrough: break
        }
    }

    nonisolated private func postMouseClick(_ button: CGMouseButton, at loc: CGPoint) {
        let (down, up): (CGEventType, CGEventType)
        switch button {
        case .left:   (down, up) = (.leftMouseDown, .leftMouseUp)
        case .right:  (down, up) = (.rightMouseDown, .rightMouseUp)
        default:      (down, up) = (.otherMouseDown, .otherMouseUp)
        }
        CGEvent(mouseEventSource: eventSource, mouseType: down,
                mouseCursorPosition: loc, mouseButton: button)?.post(tap: .cghidEventTap)
        CGEvent(mouseEventSource: eventSource, mouseType: up,
                mouseCursorPosition: loc, mouseButton: button)?.post(tap: .cghidEventTap)
    }

    nonisolated private func postKey(_ keyCode: CGKeyCode, flags: CGEventFlags) {
        let down = CGEvent(keyboardEventSource: eventSource, virtualKey: keyCode, keyDown: true)
        down?.flags = flags
        down?.post(tap: .cghidEventTap)
        let up = CGEvent(keyboardEventSource: eventSource, virtualKey: keyCode, keyDown: false)
        up?.flags = flags
        up?.post(tap: .cghidEventTap)
    }

    // MARK: — Persistence

    private func load() {
        let d = UserDefaults.standard
        if let f = d.string(forKey: "forwardAction"), let a = MouseAction(rawValue: f) {
            forwardAction = a
        }
        if let b = d.string(forKey: "backAction"), let a = MouseAction(rawValue: b) {
            backAction = a
        }
    }

    private func save() {
        UserDefaults.standard.set(forwardAction.rawValue, forKey: "forwardAction")
        UserDefaults.standard.set(backAction.rawValue, forKey: "backAction")
    }
}
