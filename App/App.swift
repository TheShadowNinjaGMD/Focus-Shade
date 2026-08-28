import SwiftUI

@main
struct FocusShadeApp: App {
  @NSApplicationDelegateAdaptor(DimmerAppDelegate.self) private var appDelegate

  var body: some Scene {
    MenuBarExtra("Focus Shade", systemImage: "rectangle.inset.filled") {
      MenuBarContent(controller: appDelegate.controller)
    }
    .menuBarExtraStyle(.window)
  }
}
