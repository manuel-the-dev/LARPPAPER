import SwiftUI

/// The app's name at the leading end of the title bar, beside the traffic lights, with the app's icon.
/// In a narrow window (`ShellModel.isCompact`) only the icon stays, so the tabs and the tools keep their room; the name
/// and version then are its tooltip. It is text, never a control.
struct PanelIdentity: View {
  @Environment(PanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  /// The version the bundle carries (`CFBundleShortVersionString`), empty when it has none.
  static let version =
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""

  var body: some View {
    let isCompact = controller.shell.isCompact
    HStack(spacing: 7) {
      Image(nsImage: AboutIcons.image(named: controller.dockIconName))
        .resizable()
        .interpolation(.high)
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
      if !isCompact {
        // A proper noun: never translated.
        Text(verbatim: "LARPPAPER")
          .font(.system(size: 13, weight: .semibold))
          .foregroundStyle(theme.surface.text.color)
      }
    }
    .lineLimit(1)
    .fixedSize()
    .padding(.horizontal, 4)
    .help(isCompact ? Self.label : "")
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(verbatim: Self.label))
    .accessibilityIdentifier("panel-identity")
  }

  /// "WallpaperMachine 1.2.3".
  static var label: String {
    version.isEmpty ? "LARPPAPER" : "LARPPAPER \(version)"
  }
}
