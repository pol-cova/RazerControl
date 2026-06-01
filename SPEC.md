# RazerControl — Feature Spec

**Date:** 2026-06-01  
**Device:** Razer DeathAdder V2 (VID=0x1532, PID=0x0084)  
**Protocol source of truth:** openrazer `razermouse_driver.c` + `razerchromacommon.c`

---

## Scope

Three deliverables, in priority order:

| # | Feature | Status |
|---|---------|--------|
| 1 | Fix ghost DPI preset buttons | Bug fix — Picker(.segmented) renders wrong in MenuBarExtra |
| 2 | Static RGB — fix command bytes | Bug fix — wrong command class/ID; color changes have no effect |
| 3 | Button assignment (side buttons) | New feature — protocol needs hardware verification first |

---

## 1. DPI Preset Fix

### Problem

`Picker(.segmented)` inside a `MenuBarExtra` popover on macOS 26 renders as a menu-style picker: only the selected item is shown with a checkmark (✓); the other preset segments appear as invisible ghost elements. This is a macOS regression in the `MenuBarExtra` popover context.

### Solution

Replace with a custom `HStack` of `Button` views, each styled explicitly with `ZStack` backgrounds. This gives full control over appearance and is guaranteed to render correctly regardless of macOS popover context.

### Acceptance criteria

- Four visible, tappable preset buttons in a horizontal row: **400 · 800 · 1K · 3K**
- The button matching the current DPI is visually highlighted (accent color background, white text)
- Non-matching buttons use a muted secondary background
- Clicking a preset button sets the DPI value AND sends the command to the mouse
- The slider continues to work; when slider is between presets, no button is highlighted
- The DPI numeric readout updates immediately when any button or slider is used

### Layout spec

```
┌──────────────────────────────────┐
│ DPI                          800 │
│ ┌──────┬──────┬──────┬──────┐   │
│ │ 400  │ 800  │  1K  │  3K  │   │  ← custom HStack, equal width
│ │      │ ████ │      │      │   │  ← active preset: accent bg
│ └──────┴──────┴──────┴──────┘   │
│ ●━━━━━━━━━━━━━━━━━━━━━━━━━━━━━  │  ← slider (100–20000, step 50)
└──────────────────────────────────┘
```

---

## 2. Static RGB — Fix Command Bytes

### Problem

The current `setStaticColor` implementation sends:
- `commandClass=0x03, commandID=0x03` → this is `razer_chroma_standard_set_led_brightness` (sets LED brightness, not color)

This is why color changes have no visible effect on the mouse.

### Correct command (from openrazer `razerchromacommon.c`)

DeathAdder V2 uses `razer_chroma_extended_matrix_effect_static`:

```
commandClass = 0x0F
commandID    = 0x02
dataSize     = 0x09
```

Arguments (`[8-87]` in the 90-byte report, i.e. `report.arguments[0..8]`):

| Index | Value | Meaning |
|-------|-------|---------|
| 0 | 0x01 | variable_storage = VARSTORE |
| 1 | led_id | 0x01 = SCROLL_WHEEL_LED, 0x04 = LOGO_LED |
| 2 | 0x01 | effect_id = static |
| 3 | 0x00 | padding |
| 4 | 0x00 | padding |
| 5 | 0x01 | padding (fixed 0x01) |
| 6 | r    | red component |
| 7 | g    | green component |
| 8 | b    | blue component |

Reference bytes from openrazer (logo red = 0xFF0000):
```
status=00 txID=3f remaining=0000 proto=00 dataSize=09 class=0f id=02
args: 01 04 01 00 00 01 FF 00 00
       ↑  ↑  ↑  ↑  ↑  ↑  ↑  ↑  ↑
      VS LED eff  -  -  1  R  G  B
```

### LED zone IDs (from openrazer `razercommon.h`)

```c
#define SCROLL_WHEEL_LED  0x01
#define LOGO_LED          0x04
```

### Changes required

1. **`RazerKit/Sources/RazerKit/Commands.swift`** — replace `setStaticColor`:
   - commandClass: `0x03` → `0x0F`
   - commandID: `0x03` → `0x02`
   - dataSize: `0x08` → `0x09`
   - Argument layout: see table above

2. **`RazerKit/Sources/RazerKit/Device.swift`** — `RGBZone` raw values already correct:
   - `scroll = 0x01` ✓
   - `logo = 0x04` ✓

3. **Tests** — update `CommandsTests.swift`:
   - `setStaticColorLogoReport` test must verify `buf[6]=0x0F, buf[7]=0x02, buf[5]=0x09`
   - Arguments at correct offsets per new layout

### Acceptance criteria

- Changing the Logo ColorPicker makes the logo LED update to the selected color
- Changing the Scroll Wheel ColorPicker makes the scroll wheel LED update
- The 14pt color-dot indicators in `LightingView` update immediately (they're bound to the same `@Observable` state — no extra work needed)
- Verified on hardware with at least red, green, blue, and white selections

---

## 3. Button Assignment (Side Buttons)

### Objective

Allow the user to remap **Button 4** (side forward) and **Button 5** (side back) to a list of common actions. Buttons 1–3 (left, right, middle) are **read-only** in the UI to prevent bricking the mouse.

### ⚠️ Protocol status: UNVERIFIED

The proposed command `class=0x02, id=0x4F` for button remapping is **not** implemented in openrazer and has not been confirmed against hardware. openrazer has no button remapping support at all.

**Before implementing any UI or protocol code**, the byte layout must be verified using one of:
1. USB HID traffic capture (Wireshark + `USBPcap` or macOS Packet Logger) while Razer Synapse sends a button remap on Windows/macOS
2. Cross-reference against a working third-party Razer implementation that documents this command

This spec defines the *intended* design; the byte layout is a placeholder pending verification.

### Proposed architecture (pending protocol verification)

#### RazerKit additions

```swift
// Commands.swift additions

public enum MouseButton: UInt8 {
    case left   = 0x01
    case right  = 0x02
    case middle = 0x03
    case forward = 0x04   // side button forward
    case back   = 0x05    // side button back
}

public enum ButtonAction: Equatable {
    case mouseButton(MouseButton)   // action type 0x01
    case keyboardKey(UInt8)         // action type 0x02, param = HID keycode
    case disabled                   // action type 0x04
}

// Device extension (PROTOCOL BYTES TBD — needs hardware verification)
public extension Device {
    func setButtonBinding(_ action: ButtonAction, forButton button: MouseButton) throws {
        // ⚠️ Placeholder — protocol bytes unverified
        // Proposed: class=0x02, id=0x4F
        // Layout TBD after USB capture
        throw DeviceError.notSupported  // until verified
    }
}
```

#### DeviceController additions

```swift
var forwardButtonAction: ButtonAction = .mouseButton(.forward)
var backButtonAction: ButtonAction = .mouseButton(.back)

func applyButtonBinding(button: MouseButton) {
    let action = button == .forward ? forwardButtonAction : backButtonAction
    do { try device.setButtonBinding(action, forButton: button) }
    catch { print("RazerControl: setButtonBinding failed — \(error)") }
}
```

#### UI: `ButtonsView.swift`

```
┌──────────────────────────────────┐
│ Buttons                           │
│                                   │
│ ── Read only ──                  │
│ Left Click      Left Click  (🔒) │
│ Right Click     Right Click (🔒) │
│ Middle Click    Middle Click(🔒) │
│                                   │
│ ── Configurable ──               │
│ Side Forward   [Forward ▾]       │
│ Side Back      [Back    ▾]       │
└──────────────────────────────────┘
```

Preset action list for configurable buttons:
- Left Click, Right Click, Middle Click
- Forward, Back (browser navigation)
- DPI Up, DPI Down (via existing `DeviceController.dpi`)
- Disable

### Acceptance criteria (when protocol is verified)

- Configurable buttons show a `Picker(.menu)` with the preset action list
- Selecting a new action immediately sends the `setButtonBinding` report
- Read-only buttons (1–3) show the current binding with a lock icon; no picker
- If `setButtonBinding` fails (unverified protocol), error is logged and no UI change occurs

---

## Not in scope for this iteration

- Macro recording/playback
- Per-DPI-stage lighting (Razer's multi-stage DPI system)
- Profile save/load (Razer on-board profiles via `class=0x06`)
- Polling rate adjustment
- Reactive/spectrum/breathing lighting effects

---

## Testing strategy

### Unit tests (RazerKitTests)

All byte-layout tests live in `RazerKit/Tests/RazerKitTests/`:

| Test file | Coverage |
|-----------|----------|
| `ReportTests.swift` | 90-byte layout, CRC, encoding |
| `CommandsTests.swift` | setDPI, setStaticColor (new layout), getFirmware |
| `DeviceTests.swift` | DeviceError/RGBZone/MouseButton/ButtonAction types |

After fixing `setStaticColor`, update `setStaticColorLogoReport` and `setStaticColorScrollZone` tests to assert the correct `class=0x0F, id=0x02` layout.

### Hardware verification (manual, CHECKPOINT 2+)

After each command change, verify on the physical mouse:
1. DPI — felt sensitivity change
2. Static color — visible LED color change on logo and scroll zones
3. Button binding — functional button remapping (after protocol is verified)

---

## File impact summary

| File | Feature 1 | Feature 2 | Feature 3 |
|------|-----------|-----------|-----------|
| `RazerKit/Sources/RazerKit/Commands.swift` | — | Fix + new ButtonAction | Add setButtonBinding |
| `RazerKit/Tests/RazerKitTests/CommandsTests.swift` | — | Update tests | Add binding tests |
| `RazerControl/Views/DPIView.swift` | Rewrite preset row | — | — |
| `RazerControl/Views/LightingView.swift` | — | No change needed | — |
| `RazerControl/Views/ButtonsView.swift` | — | — | Create new file |
| `RazerControl/Views/MenuBarView.swift` | — | — | Add ButtonsView section |
| `RazerControl/DeviceController.swift` | — | — | Add applyButtonBinding |
