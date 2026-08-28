import SwiftUI

struct MenuBarContent: View {
  @Bindable var controller: DimmingController

  var body: some View {
    Toggle(isOn: enabledBinding) {
      Label("Dim distractions", systemImage: controller.isEnabled ? "moon.fill" : "moon")
    }
    .toggleStyle(.switch)

    Divider()

    VStack(alignment: .leading, spacing: 8) {
      HStack {
        Label("Dimming", systemImage: "circle.lefthalf.filled")
        Spacer()
        Text(controller.opacity, format: .percent.precision(.fractionLength(0)))
          .foregroundStyle(.secondary)
      }
      Slider(value: $controller.opacity, in: 0...0.8) {
        Text("Dimming opacity")
      } minimumValueLabel: {
        Image(systemName: "sun.min")
      } maximumValueLabel: {
        Image(systemName: "moon.fill")
      }
      .accessibilityValue(controller.opacity.formatted(.percent.precision(.fractionLength(0))))
    }

    if controller.needsAccessibilityPermission {
      Text("Enable Accessibility for Focus Shade in System Settings to dim other apps.")
        .font(.caption)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }

    Divider()

    Button("Quit Focus Shade", systemImage: "power") {
      NSApplication.shared.terminate(nil)
    }
  }

  private var enabledBinding: Binding<Bool> {
    Binding(
      get: { controller.isEnabled },
      set: { _ in controller.toggle() }
    )
  }
}
