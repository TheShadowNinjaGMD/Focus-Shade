import AppKit

@MainActor
final class OverlayCoordinator {
  var opacity: Double = 0.55 {
    didSet {
      panels.forEach { $0.dimmingView.opacity = opacity }
    }
  }

  var shadeStyle: DimmingController.ShadeStyle = .dim {
    didSet {
      panels.forEach { $0.dimmingView.shadeStyle = shadeStyle }
    }
  }

  private var panels: [OverlayPanel] = []

  func show(cutout: CGRect, opacity: Double) {
    self.opacity = opacity
    synchronizePanels()
    for panel in panels {
      panel.dimmingView.cutout = cutout.offsetBy(dx: -panel.frame.minX, dy: -panel.frame.minY)
      panel.dimmingView.shadeStyle = shadeStyle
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
  private let glassView = NSVisualEffectView()
  private let glassMask = CAShapeLayer()

  var opacity: Double = 0.55 {
    didSet {
      glassView.alphaValue = opacity
      needsDisplay = true
    }
  }

  var cutout: CGRect = .zero {
    didSet {
      updateGlassMask()
      needsDisplay = true
    }
  }

  var shadeStyle: DimmingController.ShadeStyle = .dim {
    didSet {
      glassView.isHidden = shadeStyle != .liquidGlass
      needsDisplay = true
    }
  }

  override init(frame frameRect: NSRect) {
    super.init(frame: frameRect)
    glassView.material = .underWindowBackground
    glassView.blendingMode = .behindWindow
    glassView.state = .active
    glassView.alphaValue = opacity
    glassView.wantsLayer = true
    glassView.layer?.mask = glassMask
    addSubview(glassView)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func layout() {
    super.layout()
    glassView.frame = bounds
    updateGlassMask()
  }

  override func draw(_ dirtyRect: NSRect) {
    guard shadeStyle == .dim else { return }
    NSColor.black.withAlphaComponent(opacity).setFill()
    let shadedArea = NSBezierPath(rect: bounds)
    shadedArea.appendRoundedRect(cutout.integral, xRadius: 28, yRadius: 28)
    shadedArea.windingRule = .evenOdd
    shadedArea.fill()
  }

  private func updateGlassMask() {
    let path = CGMutablePath()
    path.addRect(bounds)
    path.addPath(CGPath(roundedRect: cutout.integral, cornerWidth: 28, cornerHeight: 28, transform: nil))
    glassMask.path = path
    glassMask.fillRule = .evenOdd
    glassMask.frame = bounds
  }
}
