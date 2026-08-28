import AppKit
import ApplicationServices
import Observation

@MainActor
@Observable
final class DimmingController {
  enum ShadeStyle: String, Equatable {
    case dim
    case liquidGlass
  }

  var isEnabled: Bool {
    didSet {
      UserDefaults.standard.set(isEnabled, forKey: Self.enabledKey)
      isEnabled ? start() : stop()
    }
  }

  var opacity: Double {
    didSet {
      let clampedOpacity = min(max(opacity, 0), 0.8)
      if opacity != clampedOpacity {
        opacity = clampedOpacity
        return
      }
      UserDefaults.standard.set(opacity, forKey: Self.opacityKey)
      overlayCoordinator.opacity = opacity
    }
  }

  var needsAccessibilityPermission = false

  var shadeStyle: ShadeStyle {
    didSet {
      UserDefaults.standard.set(shadeStyle.rawValue, forKey: Self.shadeStyleKey)
      overlayCoordinator.shadeStyle = shadeStyle
    }
  }

  var showsInDock: Bool {
    didSet {
      UserDefaults.standard.set(showsInDock, forKey: Self.showsInDockKey)
      applyDockVisibility()
    }
  }

  private static let enabledKey = "dimmingEnabled"
  private static let opacityKey = "dimmingOpacity"
  private static let shadeStyleKey = "shadeStyle"
  private static let showsInDockKey = "showsInDock"
  private let overlayCoordinator = OverlayCoordinator()
  private var activeApplicationObserver: NSObjectProtocol?
  private var trackingTimer: Timer?
  private var lastFocusedWindowFrame: CGRect?

  init() {
    isEnabled = UserDefaults.standard.bool(forKey: Self.enabledKey)
    let savedOpacity = UserDefaults.standard.object(forKey: Self.opacityKey) as? Double
    opacity = min(max(savedOpacity ?? 0.55, 0), 0.8)
    shadeStyle = ShadeStyle(rawValue: UserDefaults.standard.string(forKey: Self.shadeStyleKey) ?? "") ?? .dim
    showsInDock = UserDefaults.standard.bool(forKey: Self.showsInDockKey)
  }

  func toggle() {
    if !isEnabled && !isAccessibilityTrusted(prompt: true) {
      needsAccessibilityPermission = true
      return
    }
    needsAccessibilityPermission = false
    isEnabled.toggle()
  }

  func applyDockVisibility() {
    NSApp.setActivationPolicy(showsInDock ? .regular : .accessory)
  }

  func start() {
    guard isAccessibilityTrusted(prompt: true) else {
      needsAccessibilityPermission = true
      isEnabled = false
      return
    }

    needsAccessibilityPermission = false
    overlayCoordinator.opacity = opacity
    overlayCoordinator.shadeStyle = shadeStyle
    installActiveApplicationObserver()
    updateFocusedWindow()

    // App-activation notifications handle the common case immediately. This
    // modest timer only follows move/resize changes in the same app, and redraws
    // only when Accessibility reports a different focused-window frame.
    trackingTimer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] _ in
      Task { @MainActor [weak self] in
        self?.updateFocusedWindow()
      }
    }
  }

  func stop() {
    overlayCoordinator.hide()
    lastFocusedWindowFrame = nil
    trackingTimer?.invalidate()
    trackingTimer = nil
    if let activeApplicationObserver {
      NSWorkspace.shared.notificationCenter.removeObserver(activeApplicationObserver)
      self.activeApplicationObserver = nil
    }
  }

  private func isAccessibilityTrusted(prompt: Bool) -> Bool {
    let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt] as CFDictionary
    return AXIsProcessTrustedWithOptions(options)
  }

  private func installActiveApplicationObserver() {
    guard activeApplicationObserver == nil else { return }
    activeApplicationObserver = NSWorkspace.shared.notificationCenter.addObserver(
      forName: NSWorkspace.didActivateApplicationNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      Task { @MainActor [weak self] in
        self?.updateFocusedWindow()
      }
    }
  }

  private func updateFocusedWindow() {
    guard isEnabled else { return }
    guard let application = NSWorkspace.shared.frontmostApplication,
          application.bundleIdentifier != Bundle.main.bundleIdentifier,
          let frame = focusedWindowFrame(for: application.processIdentifier) else {
      overlayCoordinator.hide()
      return
    }

    guard frame != lastFocusedWindowFrame else { return }
    lastFocusedWindowFrame = frame
    overlayCoordinator.show(cutout: frame, opacity: opacity)
  }

  private func focusedWindowFrame(for processIdentifier: pid_t) -> CGRect? {
    let applicationElement = AXUIElementCreateApplication(processIdentifier)
    var focusedWindow: CFTypeRef?
    guard AXUIElementCopyAttributeValue(
      applicationElement,
      kAXFocusedWindowAttribute as CFString,
      &focusedWindow
    ) == .success, let windowElement = focusedWindow else {
      return nil
    }

    var positionValue: CFTypeRef?
    var sizeValue: CFTypeRef?
    guard AXUIElementCopyAttributeValue(windowElement as! AXUIElement, kAXPositionAttribute as CFString, &positionValue) == .success,
          AXUIElementCopyAttributeValue(windowElement as! AXUIElement, kAXSizeAttribute as CFString, &sizeValue) == .success,
          let positionValue, let sizeValue else {
      return nil
    }

    var position = CGPoint.zero
    var size = CGSize.zero
    guard AXValueGetValue(positionValue as! AXValue, .cgPoint, &position),
          AXValueGetValue(sizeValue as! AXValue, .cgSize, &size) else {
      return nil
    }

    // Accessibility coordinates start at the top-left of the main display;
    // AppKit's global screen coordinates start at the bottom-left. Converting
    // through the main screen makes the transparent cutout align on every display.
    guard let mainScreen = NSScreen.screens.first else { return nil }
    let appKitY = mainScreen.frame.maxY - position.y - size.height
    return CGRect(origin: CGPoint(x: position.x, y: appKitY), size: size)
  }
}
