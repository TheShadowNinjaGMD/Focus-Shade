import AppKit

@MainActor
final class DimmerAppDelegate: NSObject, NSApplicationDelegate {
  let controller = DimmingController()

  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    if controller.isEnabled {
      controller.start()
    }
  }

  func applicationWillTerminate(_ notification: Notification) {
    controller.stop()
  }
}
