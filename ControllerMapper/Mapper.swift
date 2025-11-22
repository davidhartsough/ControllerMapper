import Foundation

enum Joystick: String {
    case left = "L"
    case right = "R"
}
enum Axis: String {
    case x = "X"
    case y = "Y"
}
enum Trigger: String {
    case left = "L"
    case right = "R"
}
enum ButtonState: String {
    case down
    case up
}
enum DPadDirection: String {
    case up
    case down
    case left
    case right
}
private enum MainActions: String {
    case dictate
    case record
    case copy
    case paste
    case expose
    case selectall
    case switchapps
    case undo
    case find
}
private func execAction(_ action: MainActions) {
    switch action {
    case MainActions.copy:
        simulateHotKeyCombo([HotKeyMods.cmd], MainKeys.c)
    case MainActions.paste:
        simulateHotKeyCombo([HotKeyMods.cmd, HotKeyMods.shift], MainKeys.v)
    case MainActions.selectall:
        simulateHotKeyCombo([HotKeyMods.cmd], MainKeys.a)
    case MainActions.dictate:
        simulateHotKeyCombo([HotKeyMods.fn], MainKeys.d)
    case MainActions.record:
        simulateHotKeyCombo([HotKeyMods.opt], MainKeys.space)
    case MainActions.expose:
        simulateHotKeyCombo([HotKeyMods.ctrl], MainKeys.up)
    case MainActions.switchapps:
        simulateHotKeyCombo([HotKeyMods.cmd], MainKeys.tab)
    case MainActions.find:
        simulateHotKeyCombo([HotKeyMods.cmd], MainKeys.f)
    default:
        print("invalid action")
    }
}
private var isInAltMode: Bool = false
func pullTrigger(_ trigger: Trigger, _ state: ButtonState) {
    switch trigger {
    case Trigger.left:
        print("pulled left trigger \(state)")
        isInAltMode = state == ButtonState.down
    case Trigger.right:
        print("pulled right trigger \(state)")
        let shiftKey = MainKeys.shift
        state == ButtonState.down ? holdKey(shiftKey) : releaseKey(shiftKey)
    }
}
func pushButton(_ button: String, _ state: ButtonState) {
    if state == ButtonState.up { return }
    print("Button: \(button) [isInAltMode: \(isInAltMode)]")
    switch button {
    case "A":
        isInAltMode ? rightClick() : leftClick()
    case "B":
        isInAltMode
            ? execAction(MainActions.dictate) : execAction(MainActions.record)
    case "X":
        isInAltMode
            ? execAction(MainActions.paste) : execAction(MainActions.copy)
    case "Y":
        isInAltMode
            ? execAction(MainActions.switchapps)
            : execAction(MainActions.expose)
    case "LB":
        simulateHotKeyCombo([HotKeyMods.cmd], MainKeys.left)
    case "RB":
        simulateHotKeyCombo([HotKeyMods.cmd], MainKeys.right)
    //case "LT":
    //case "RT":
    case "Back":
        isInAltMode
            ? execAction(MainActions.undo) : pressKey(MainKeys.backspace)
    case "Start":
        isInAltMode
            ? execAction(MainActions.selectall) : pressKey(MainKeys.enter)
    //case "LS":
    //case "RS":
    default:
        print("invalid button: \(button)")
    }
}
private func getArrowKey(_ dir: DPadDirection) -> MainKeys {
    switch dir {
    case DPadDirection.up: return MainKeys.up
    case DPadDirection.down: return MainKeys.down
    case DPadDirection.right: return MainKeys.right
    case DPadDirection.left: return MainKeys.left
    }
}
//private var lastDir: MainKeys = MainKeys.up
func dPadPress(_ dir: DPadDirection) {
    print("D Pad: \(dir) [isInAltMode: \(isInAltMode)]")
    let arrowKey = getArrowKey(dir)
    if isInAltMode {
        simulateHotKeyCombo([HotKeyMods.opt], arrowKey)
    } else {
        //lastDir = arrowKey
        pressKey(arrowKey)
    }
}
//func dPadRelease() {
//    releaseKey(lastDir)
//}

private let deadzone = 0.1
private var currX = 0.0
private var currY = 0.0
private var scrollX = 0.0
private var scrollY = 0.0
func joystickUpdate(_ stick: Joystick, _ axis: Axis, _ value: Double) {
    // print("Joystick \(stick).\(axis) = \(value)")
    let safeVal = abs(value) > deadzone ? value : 0.0
    switch stick {
    case Joystick.left:
        switch axis {
        case Axis.x: currX = safeVal
        case Axis.y: currY = safeVal
        }
    case Joystick.right:
        switch axis {
        case Axis.x: scrollX = safeVal
        case Axis.y: scrollY = safeVal
        }
    }
}
private var heartbeat: Timer?
func startHeartbeat() {
    print("start heartbeat")
    heartbeat?.invalidate()
    // 0.016 seconds is approximately 60 Frames Per Second
    heartbeat = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) {
        _ in
        joystickHeartbeat()
    }
}
private func joystickHeartbeat() {
    moveMouse(currX, currY)
    scroll(scrollX, scrollY)
}
