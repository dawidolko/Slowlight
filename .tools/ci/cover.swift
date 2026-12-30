/* An opaque window over the whole free area of the screen, for 12 seconds. The CI test covers the wallpaper with it. */
import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let area = NSScreen.main!.visibleFrame
let window = NSWindow(contentRect: area, styleMask: [.borderless], backing: .buffered, defer: false)
window.backgroundColor = .darkGray
window.orderFrontRegardless()
DispatchQueue.main.asyncAfter(deadline: .now() + 12) { exit(0) }
app.run()
