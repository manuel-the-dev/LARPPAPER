import SwiftUI

extension LibraryViewMode {
  @MainActor var title: String {
    switch self {
    case .gallery: L("Gallery")
    case .preview: L("Preview")
    case .displays: L("Displays")
    }
  }

  var symbol: String {
    switch self {
    case .gallery: "square.grid.2x2"
    case .preview: "photo.on.rectangle"
    case .displays: "display.2"
    }
  }
}

/// The three presentations of the library, as symbols; it shares its line with the header's controls.
struct InstalledViewBar: View {
  @Environment(PanelController.self) private var controller
  @Environment(\.panelTheme) private var theme
  @Environment(\.colorSchemeContrast) private var contrast
  @FocusState private var focus: LibraryViewMode?

  var body: some View {
    let model = controller.library
    HStack(spacing: 2) {
      ForEach(LibraryViewMode.allCases, id: \.self) { mode in
        let selected = model.viewMode == mode
        Button { model.setViewMode(mode) } label: {
          Image(systemName: mode.symbol)
          .frame(width: 16)
          .accessibilityHidden(true)
          .font(.panel(.label))
          .foregroundStyle(selected ? theme.accent.accent.color : theme.surface.muted.color)
          .padding(.horizontal, 7)
          .frame(minHeight: 24)
          .background {
            if selected {
              RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(theme.surface.segmentSelected.color)
                .overlay {
                  if contrast == .increased {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                      .strokeBorder(theme.accent.focus.color, lineWidth: 1.5)
                  }
                }
                .shadow(color: .black.opacity(0.12), radius: 1, y: 1)
            }
          }
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .settingsRadioKeys(mode, in: LibraryViewMode.allCases, focus: $focus) { model.setViewMode($0) }
        .accessibilityLabel(Text(verbatim: mode.title))
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("library-mode-\(mode.rawValue)")
        .help(mode.title)
      }
    }
    .padding(3)
    .background(theme.surface.well.color, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
    .fixedSize()
    .accessibilityElement(children: .contain)
    .accessibilityLabel(Text("Library view"))
    .accessibilityIdentifier("library-view")
  }
}

/// Personal labels never become Workshop tags or builtin flags, even when spelled the same.
struct LibraryPersonalFilters: View {
  var stacked = false
  @Environment(PanelController.self) private var controller

  var body: some View {
    let model = controller.library
    let selected = model.filter.personalTags ?? []
    let rating = model.filter.minimumRating
    let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 6))
    layout {
      Menu {
        ForEach(model.availablePersonalTags, id: \.self) { tag in
          Toggle(isOn: Binding(get: { model.filter.requiresPersonalTag(tag) }, set: { model.setPersonalTag(tag, $0) })) {
            Text(verbatim: tag)
          }
        }
      } label: {
        Label {
          Text("My tags")
        } icon: {
          Image(systemName: "tag")
        }
      }
      .menuStyle(.button)
      .buttonStyle(.panelCapsule(isActive: !selected.isEmpty))
      .disabled(model.availablePersonalTags.isEmpty)
      .accessibilityValue(Text(verbatim: selected.joined(separator: ", ")))
      .accessibilityIdentifier("library-personal-tags")
      Menu {
        Picker("Filter by personal rating", selection: Binding(
          get: { model.filter.minimumRating ?? 0 },
          set: { model.setMinimumRating($0 == 0 ? nil : $0) }
        )) {
          Text("Any").tag(0)
          ForEach(1...5, id: \.self) { value in
            Text(verbatim: SmartPlaylistFormatting.minimumRatingTitle(value)).tag(value)
          }
        }
        .pickerStyle(.inline)
      } label: {
        Label {
          Text(verbatim: rating.map { SmartPlaylistFormatting.minimumRatingTitle($0) } ?? L("Rating"))
            .lineLimit(1)
        } icon: {
          Image(systemName: "star")
        }
      }
      .menuStyle(.button)
      .buttonStyle(.panelCapsule(isActive: rating != nil))
      .accessibilityLabel(Text("Filter by personal rating"))
      .accessibilityValue(Text(verbatim: SmartPlaylistFormatting.minimumRatingTitle(rating)))
      .accessibilityIdentifier("library-minimum-rating")
    }
  }
}

struct InstalledRevealBar: View {
  @Environment(PanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  var body: some View {
    let model = controller.library
    if model.isRevealing || model.inspectedOutsideResults {
      HStack(spacing: 8) {
        if model.isRevealing {
          Button {
            model.returnToResults()
          } label: {
            Label("Return to results", systemImage: "arrow.backward")
          }
          .accessibilityIdentifier("library-return-results")
        } else if let id = controller.selectedWallpaperID, let row = controller.libraryRow(id: id) {
          Text(verbatim: row.title)
            .font(.panel(.calloutStrong))
            .lineLimit(1)
            .layoutPriority(-1)
          Text("Outside the current results")
            .font(.panel(.callout))
            .fixedSize(horizontal: false, vertical: true)
          Spacer(minLength: 0)
          Button("Reveal") { model.revealInGallery([id]) }
            .fixedSize()
            .accessibilityIdentifier("library-reveal-inspected")
        }
      }
      .buttonStyle(.panelCardLink)
      .foregroundStyle(theme.surface.text.color)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, 12)
      .padding(.vertical, 6)
      .background(theme.accent.accent.color.opacity(0.09), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
      .padding(.horizontal, 20)
      .padding(.bottom, 4)
    }
  }
}
