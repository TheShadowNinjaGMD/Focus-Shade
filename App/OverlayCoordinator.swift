import AppKit

@MainActor
final class OverlayCoordinator {
  var opacity: Double = 0.55 {
    didSet {
      panels.forEach { $0.dimmingView.opacity = opacity }
    }
  }

  private var panels: [OverlayPanel] = []

  func show(cutout: CGRect, opacity: Double) {
    self.opacity = opacity
    synchronizePanels()
    for panel in panels {
      panel.dimmingView.cutout = cutout.offsetBy(dx: -panel.frame.minX, dy: -panel.frame.minY)
      panel.orderFrontRegardless()
    }
  }

  func hide() {
    panels.forEach { $0.orderOut(nil) }
  }

  private func synchronizePanels() {
    let screens = NSScreen.screens
    if panels.count != screens.count || zip(panels, screens).contains(where: { $0.frame != $1.frame }) {
      panels.forEach { $0.orderOut(nil) }
      panels = screens.map(OverlayPanel.init(screen:))
    }
  }
}

@MainActor
private final class OverlayPanel: NSPanel {
  let dimmingView = DimmingOverlayView()

  init(screen: NSScreen) {
    super.init(
      contentRect: screen.frame,
      styleMask: [.nonactivatingPanel, .borderless],
      backing: .buffered,
      defer: false
    )
    level = .screenSaver
    collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
    isOpaque = false
    backgroundColor = .clear
    hasShadow = false
    ignoresMouseEvents = true
    contentView = dimmingView
  }
}

@MainActor
private final class DimmingOverlayView: NSView {
  var opacity: Double = 0.55 {
    didSet { needsDisplay = true }
  }

  var cutout: CGRect = .zero {
    didSet { needsDisplay = true }
  }

  override func draw(_ dirtyRect: NSRect) {
    NSColor.black.withAlphaComponent(opacity).setFill()
    let shadedArea = NSBezierPath(rect: bounds)
    shadedArea.appendRect(cutout.integral)
    shadedArea.windingRule = .evenOdd
    shadedArea.fill()
  }
}
