import SwiftUI

struct MenuBarContent: View {
  @Bindable var controller: DimmingController

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      DimmingToggle(controller: controller)
      Divider()
      OpacityControls(controller: controller)
      AppearanceControls(controller: controller)
      Divider()
      DockControls(controller: controller)
      PermissionMessage(needsAccessibilityPermission: controller.needsAccessibilityPermission)
      Divider()
      MenuFooter()
    }
    .padding(16)
    .frame(minWidth: 310)
    .foregroundStyle(.primary)
    .tint(.indigo)
    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
  }
}

private struct DimmingToggle: View {
  @Bindable var controller: DimmingController

  var body: some View {
    Toggle(isOn: enabledBinding) {
      Label("Dim distractions", systemImage: controller.isEnabled ? "moon.fill" : "moon")
        .font(.headline)
    }
    .toggleStyle(.switch)
  }

  private var enabledBinding: Binding<Bool> {
    Binding(
      get: { controller.isEnabled },
      set: { _ in controller.toggle() }
    )
  }
}

private struct OpacityControls: View {
  @Bindable var controller: DimmingController

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack {
        Label("Shade intensity", systemImage: "circle.lefthalf.filled")
        Spacer()
        Text(controller.opacity, format: .percent.precision(.fractionLength(0)))
          .foregroundStyle(.secondary)
      }
      Slider(value: $controller.opacity, in: 0...0.8) {
        Text("Shade intensity")
      } minimumValueLabel: {
        Image(systemName: "sun.min")
      } maximumValueLabel: {
        Image(systemName: "moon.fill")
      }
      .accessibilityValue(controller.opacity.formatted(.percent.precision(.fractionLength(0))))
    }
  }
}

private struct AppearanceControls: View {
  @Bindable var controller: DimmingController

  var body: some View {
    Toggle(isOn: liquidGlassBinding) {
      Label("Liquid Glass", systemImage: "sparkles.rectangle.stack")
    }
    .toggleStyle(.switch)
  }

  private var liquidGlassBinding: Binding<Bool> {
    Binding(
      get: { controller.shadeStyle == .liquidGlass },
      set: { controller.shadeStyle = $0 ? .liquidGlass : .dim }
    )
  }
}

private struct DockControls: View {
  @Bindable var controller: DimmingController

  var body: some View {
    Toggle(isOn: $controller.showsInDock) {
      Label("Show in Dock", systemImage: "dock.rectangle")
    }
    .toggleStyle(.switch)
  }
}

private struct PermissionMessage: View {
  let needsAccessibilityPermission: Bool

  var body: some View {
    if needsAccessibilityPermission {
      Text("Enable Accessibility for Focus Shade in System Settings to dim other apps.")
        .font(.caption)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
  }
}

private struct MenuFooter: View {
  var body: some View {
    Button("Quit Focus Shade", systemImage: "power") {
      NSApplication.shared.terminate(nil)
    }
  }
}
