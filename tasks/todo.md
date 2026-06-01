# RazerControl — Task List

## Phase 1: Project Foundation

- [x] **T1** Disable sandbox + MenuBarExtra skeleton
  - Set `ENABLE_APP_SANDBOX = NO` in `project.pbxproj` (Debug + Release for app target)
  - Replace `WindowGroup`/`ContentView` with `MenuBarExtra` + placeholder popover in `RazerControlApp.swift`
  - Verified: clean build, menu bar icon, no Dock presence

---

## CHECKPOINT 1 ✓
> App builds, appears in menu bar only, no sandbox errors.

---

## Phase 2: Protocol Layer (RazerKit)

- [x] **T2** RazerKit package + Report.swift
  - `RazerKit/Package.swift` created (swift-tools-version 5.10)
  - `Report.swift` implemented — 90-byte struct + CRC
  - Verified: 10/10 tests pass, firmware bytes match razerctl reference

- [x] **T3** Device.swift + wire package into Xcode target
  - `Device.swift` with IOHIDManager, connect/disconnect, send/request
  - `DeviceError` and `RGBZone` enums defined
  - Local package wired via `project.pbxproj` (XCLocalSwiftPackageReference)
  - Verified: 13/13 tests pass, Xcode BUILD SUCCEEDED

- [x] **T4** Commands.swift
  - `getFirmware()`, `setDPI()`, `setStaticColor()` implemented
  - Verified: 18/18 tests pass, Xcode BUILD SUCCEEDED
  - ⚠️ Hardware verification (CHECKPOINT 2) pending — requires mouse plugged in

---

## CHECKPOINT 2 — ⚠️ MANUAL VERIFICATION NEEDED
> Plug in the DeathAdder V2 and run the app. Confirm:
> 1. Firmware string appears in the menu bar popover header
> 2. Moving the DPI slider and releasing it changes mouse sensitivity
> 3. Changing the Logo color changes the mouse logo LED
> 4. Changing the Scroll color changes the scroll wheel LED

---

## Phase 3: App Layer

- [x] **T5** DeviceController.swift
  - `@Observable` class, connects on init, `applyDPI()` + `applyColor(zone:)`

- [x] **T6** App.swift + MenuBarView.swift + DPIView.swift
  - `@State private var controller` injected via `.environment(controller)`
  - Header with firmware, status dot; DPIView with slider 100–20000 step 50

- [x] **T7** LightingView.swift
  - Two `ColorPicker` controls (logo + scroll) wired to `applyColor(zone:)`

- [x] **T8** Launch at login toggle
  - `SMAppService.mainApp` register/unregister in `MenuBarView`

---

## ⚠️ Remaining Manual Verification

Run the app with the mouse connected and verify all hardware commands work.
See CHECKPOINT 2 above.

The `ContentView.swift` placeholder file can be deleted from the project once
you've confirmed everything builds in Xcode with the mouse present.
