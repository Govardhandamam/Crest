// keys ctrltab <hold ms>: Control down, Tab tapped, Control released after the hold.
import CoreGraphics
import Foundation
let ms = UInt32(CommandLine.arguments[2])!
func key(_ code: CGKeyCode, _ down: Bool, _ flags: CGEventFlags) {
    let e = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down); e?.flags = flags; e?.post(tap: .cghidEventTap)
}
key(59, true, .maskControl); usleep(15000); key(48, true, .maskControl); usleep(15000); key(48, false, .maskControl)
usleep(ms * 1000 - min(ms * 1000, 15000)); key(59, false, [])
