import Cocoa
import CoreGraphics
import Foundation

private func click(button: CGMouseButton) {
    guard let loc = CGEvent(source: nil)?.location else { return }

    let downType: CGEventType =
        button == .left ? .leftMouseDown : .rightMouseDown
    let upType: CGEventType = button == .left ? .leftMouseUp : .rightMouseUp

    guard
        let mouseDown = CGEvent(
            mouseEventSource: nil,
            mouseType: downType,
            mouseCursorPosition: loc,
            mouseButton: button
        ),
        let mouseUp = CGEvent(
            mouseEventSource: nil,
            mouseType: upType,
            mouseCursorPosition: loc,
            mouseButton: button
        )
    else { return }

    mouseDown.post(tap: .cghidEventTap)
    mouseUp.post(tap: .cghidEventTap)
    print("click")
}
func holdClick() {
    // TODO
}
func releaseClick() {
    // TODO
}
func leftClick() {
    click(button: .left)
}
func rightClick() {
    click(button: .right)
}

private let speed = 15.0
func moveMouse(_ x: Double, _ y: Double) {
    guard let loc = CGEvent(source: nil)?.location else { return }
    let dx = x * speed
    let dy = y * speed
    let newX = loc.x + dx
    let newY = loc.y + dy
    let newLoc = CGPoint(x: newX, y: newY)
    guard
        let moveEvent = CGEvent(
            mouseEventSource: nil,
            mouseType: .mouseMoved,
            mouseCursorPosition: newLoc,
            mouseButton: .left
        )
    else { return }
    moveEvent.post(tap: .cghidEventTap)
    // print("moved mouse: \(x), \(y)")
}

private let scrollSensitivity = 4.0
func scroll(_ x: Double, _ y: Double) {
    let scrollX = Int32(x * scrollSensitivity)
    let scrollY = Int32(y * scrollSensitivity * -1)
    guard
        let scrollEvent = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .line,  // or .pixels
            wheelCount: 2,
            wheel1: scrollY,
            wheel2: scrollX,
            wheel3: 0
        )
    else { return }
    scrollEvent.post(tap: .cghidEventTap)
    // print("scrolled: \(x), \(y)")
}

enum MainKeys: String {
    case a
    case c
    case v
    case z
    case d
    case f
    case up
    case down
    case left
    case right
    case tab
    case enter
    case delete
    case backspace
    case shift
    case space
}
private func getKeyCode(_ key: MainKeys) -> CGKeyCode {
    switch key {
    case MainKeys.a: return 0
    case MainKeys.c: return 8
    case MainKeys.v: return 9
    case MainKeys.z: return 6
    case MainKeys.d: return 2
    case MainKeys.f: return 3
    case MainKeys.up: return 126
    case MainKeys.down: return 125
    case MainKeys.left: return 123
    case MainKeys.right: return 124
    case MainKeys.tab: return 48
    case MainKeys.enter: return 36
    case MainKeys.delete, MainKeys.backspace: return 51
    case MainKeys.shift: return 56
    case MainKeys.space: return 49
    }
}
/*
Command: 55
Shift: 56
Option: 58
Control: 59
*/
func pressKey(_ key: MainKeys) {
    let keyCode = getKeyCode(key)
    guard
        let keyDown = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: true
        ),
        let keyUp = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: false
        )
    else { return }
    keyDown.post(tap: .cghidEventTap)
    keyUp.post(tap: .cghidEventTap)
    print("pushed: \(key)")
}
func holdKey(_ key: MainKeys) {
    let keyCode = getKeyCode(key)
    guard
        let keyDown = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: true
        )
    else { return }
    keyDown.post(tap: .cghidEventTap)
    print("holding: \(key)")
}
func releaseKey(_ key: MainKeys) {
    let keyCode = getKeyCode(key)
    guard
        let keyUp = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: false
        )
    else { return }
    keyUp.post(tap: .cghidEventTap)
}
enum HotKeyMods: String {
    case cmd
    case shift
    case opt
    case ctrl
    case fn
}
func simulateHotKeyCombo(_ modifiers: [HotKeyMods], _ key: MainKeys) {
    // 1. Convert string array to CGEventFlags
    var flags = CGEventFlags()
    for mod in modifiers {
        //switch mod.lowercased() {
        //case "cmd", "command":
        //    flags.insert(.maskCommand)
        //case "shift":
        //    flags.insert(.maskShift)
        //case "opt", "alt", "option":
        //    flags.insert(.maskAlternate)
        //case "ctrl", "control":
        //    flags.insert(.maskControl)
        //case "fn", "func", "function":
        //    flags.insert(.maskSecondaryFn)
        switch mod {
        case HotKeyMods.cmd:
            flags.insert(.maskCommand)
        case HotKeyMods.shift:
            flags.insert(.maskShift)
        case HotKeyMods.opt:
            flags.insert(.maskAlternate)
        case HotKeyMods.ctrl:
            flags.insert(.maskControl)
        case HotKeyMods.fn:
            flags.insert(.maskSecondaryFn)
        }
    }
    let keyCode = getKeyCode(key)
    // 2. Create events
    guard
        let keyDown = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: true
        ),
        let keyUp = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: false
        )
    else { return }
    // 3. Apply flags to BOTH down and up events
    keyDown.flags = flags
    keyUp.flags = flags
    // 4. Post events
    keyDown.post(tap: .cghidEventTap)
    keyUp.post(tap: .cghidEventTap)
    print("executed hotkey ending in: \(key)")
}

// Spotify
/*
import AppKit // Required for NSAppleScript

func toggleSpotifyPlayPause() {
    let scriptString = "tell application \"Spotify\" to playpause"
    if let appleScript = NSAppleScript(source: scriptString) {
        var error: NSDictionary?
        appleScript.executeAndReturnError(&error)
        if let error = error {
            print("AppleScript execution failed: \(error)")
        } else {
            print("Spotify play/pause command sent successfully.")
        }
    } else {
        print("Could not create NSAppleScript object.")
    }
}
*/
