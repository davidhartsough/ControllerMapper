import Foundation
import IOKit.hid

class GamepadMonitor {
    private var manager: IOHIDManager!
    init() {
        manager = IOHIDManagerCreate(
            kCFAllocatorDefault,
            IOOptionBits(kIOHIDOptionsTypeNone)
        )

        // Accept any Joystick / Gamepad / Multi-Axis Controller
        let gamepadMatch: [[String: Any]] = [
            [
                kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop,
                kIOHIDDeviceUsageKey: kHIDUsage_GD_GamePad,
            ],
            [
                kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop,
                kIOHIDDeviceUsageKey: kHIDUsage_GD_Joystick,
            ],
            [
                kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop,
                kIOHIDDeviceUsageKey: kHIDUsage_GD_MultiAxisController,
            ],
        ]

        IOHIDManagerSetDeviceMatchingMultiple(manager, gamepadMatch as CFArray)

        let matching: CFDictionary =
            [
                kIOHIDVendorIDKey: 0x046d,
                kIOHIDProductIDKey: 0xc216,
            ] as CFDictionary

        IOHIDManagerSetDeviceMatching(manager, matching)

        let context = UnsafeMutableRawPointer(
            Unmanaged.passUnretained(self).toOpaque()
        )

        // Device Connected
        IOHIDManagerRegisterDeviceMatchingCallback(
            manager,
            { context, result, sender, device in
                print("Gamepad connected: \(device)")
                let name =
                    IOHIDDeviceGetProperty(device, kIOHIDProductKey as CFString)
                    as? String ?? "Unknown Device"
                print("Controller Detected: \(name)")
            },
            context
        )

        // Device Removed
        IOHIDManagerRegisterDeviceRemovalCallback(
            manager,
            { context, result, sender, device in
                print("Controller Disconnected")
                print("Gamepad disconnected: \(device)")
            },
            context
        )

        // Register input callback
        IOHIDManagerRegisterInputValueCallback(
            manager,
            { context, result, sender, value in
                inputValueCallback(value)
            },
            context
        )

        // Open system-wide access — triggers Input Monitoring permission dialog
        let openResult = IOHIDManagerOpen(
            manager,
            IOOptionBits(kIOHIDOptionsTypeNone)
        )
        if openResult == kIOReturnSuccess {
            print("HID Manager opened successfully")
            print("Listening for gamepad input...")
        } else {
            print(
                "Failed to open HID Manager. IOHIDManagerOpen returned error: \(openResult)"
            )
        }

        // Schedule on runloop so events keep flowing
        IOHIDManagerScheduleWithRunLoop(
            manager,
            // CFRunLoopGetCurrent(),
            CFRunLoopGetMain(),
            CFRunLoopMode.defaultMode.rawValue
        )

        print("HID Manager initialized and running.")
        startHeartbeat()
    }
    deinit {
        IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerUnscheduleFromRunLoop(
            manager,
            CFRunLoopGetCurrent(),
            CFRunLoopMode.defaultMode.rawValue
        )
    }
}

// MARK: - Input Value Callback

private func inputValueCallback(_ value: IOHIDValue) {
    let element = IOHIDValueGetElement(value)
    let usagePage = IOHIDElementGetUsagePage(element)
    let usage = IOHIDElementGetUsage(element)
    let raw = IOHIDValueGetIntegerValue(value)

    // MARK: BUTTONS
    if usagePage == kHIDPage_Button {
        let buttonName = mapButton(Int(usage))
        let state = (raw > 0) ? ButtonState.down : ButtonState.up
        if buttonName == "LT" || buttonName == "RT" {
            let trigger = buttonName == "LT" ? Trigger.left : Trigger.right
            pullTrigger(trigger, state)
            return
        }
        pushButton(buttonName, state)
        return
    }

    if usagePage == kHIDPage_GenericDesktop {
        // MARK: DPAD (Hat Switch)
        if usage == kHIDUsage_GD_Hatswitch {
            mapDPad(raw)
            return
        }

        // Analog values (joysticks)
        let lMin = IOHIDElementGetLogicalMin(element)
        let lMax = IOHIDElementGetLogicalMax(element)

        // Normalize axis value to -1.0 to 1.0 (assuming bipolar axes)
        let normalized = normalize(lMin, lMax, raw)
        // MARK: AXES: Joysticks & Triggers
        switch Int(usage) {
        case kHIDUsage_GD_X:
            joystickUpdate(Joystick.left, Axis.x, normalized)
        case kHIDUsage_GD_Y:
            joystickUpdate(Joystick.left, Axis.y, normalized)

        case 50:
            joystickUpdate(Joystick.right, Axis.x, normalized)
        case kHIDUsage_GD_Rz:
            joystickUpdate(Joystick.right, Axis.y, normalized)

        default:
            print(Int(usage))
            break
        }
    }
}

private func normalize(_ lmin: Int, _ lmax: Int, _ raw: Int) -> Double {
    if lmax == lmin { return 0.0 }
    let diff = Double(lmax - lmin)
    let rawmlmin = Double(raw - lmin)
    let normalized = 2.0 * (rawmlmin / diff) - 1.0
    return abs(normalized) < 0.1 ? 0.0 : normalized
}

// MARK: - Button Mapping

private func mapButton(_ usage: Int) -> String {
    switch usage {
    case 1: return "X"
    case 2: return "A"
    case 3: return "B"
    case 4: return "Y"
    case 5: return "LB"
    case 6: return "RB"
    case 7: return "LT"
    case 8: return "RT"
    case 9: return "Back"
    case 10: return "Start"
    case 11: return "LS"
    case 12: return "RS"
    default: return "Button\(usage)"
    }
}

// MARK: - D-Pad Mapping

private func mapDPad(_ v: Int) {
    // v maps as:
    // 0 = Up
    // 1 = Up+Right
    // 2 = Right
    // 3 = Down+Right
    // 4 = Down
    // 5 = Down+Left
    // 6 = Left
    // 7 = Up+Left
    // 8 = released

    switch v {
    case 0: dPadPress(DPadDirection.up)
    case 2: dPadPress(DPadDirection.right)
    case 4: dPadPress(DPadDirection.down)
    case 6: dPadPress(DPadDirection.left)
    default:
        // Release all dpad directions
        print("dpad release")
        // dPadRelease()
    }
}
