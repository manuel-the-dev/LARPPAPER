import SwiftUI

/// What the inspector says about the wallpaper under its header: why a download was not applied, an
/// update, the shared resources a scene still needs, the last failure, a display whose host is
/// loading or has a problem, and what to know about the wallpaper's type.
struct InspectorNotices: View {
  let row: LibraryRow

  @Environment(PanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  var body: some View {
    let id = row.id
    let failure = controller.activationFailures[id]
    // A wallpaper that plays says so on the desktop: only loading and problems are worth a card.
    let hosts = controller.hostStates(for: id).filter { $0.phase != .ready || $0.hasAudioWarning }
    let updateNotice = controller.workshopUpdateNotice(for: id)
    let workshopCopy = controller.hasWorkshopInstallation(id)
    let note = workshopCopy ? controller.workshopApplyNote(for: id) : nil
    let request = workshopCopy ? controller.downloadRequestRow(for: id) : nil
    let job = workshopCopy ? controller.steamDownloadRow(for: id) : nil
    // An update or a reinstall that will take the wallpaper's place says where it waits and whether
    // it applies itself when it arrives.
    let appliesOnArrival =
      request.map(\.appliesOnArrival) ?? (job?.isPending == true ? job?.appliesOnArrival : nil)
    VStack(alignment: .leading, spacing: 10) {
      if let note {
        InspectorNotice {
          Text(verbatim: note).textSelection(.enabled)
        }
        .accessibilityElement(children: .combine)
        .announcing(note)
      }
      if let updateNotice {
        UpdateNoticeView(id: id, notice: updateNotice)
      }
      if let request {
        InspectorNote(verbatim: request.stage.hint)
      }
      if appliesOnArrival == true {
        InspectorNote("Will apply when the download finishes.")
      }
      // Missing resources come before any failure: that is what keeps the scene from playing, and
      // getting them is the way forward, where a failure's report link is not.
      if controller.workshopSceneAssetsAreMissing(for: row) {
        SceneResourcesNotice()
      }
      if let failure {
        FailureNoticeView(row: row, failure: failure)
      }
      ForEach(hosts) { host in
        HostStatusView(row: host)
      }
      if controller.offersShowInDownloads(for: id) {
        Button("Show in downloads") { controller.downloads.showDownloads() }
          .buttonStyle(.panelLink)
          .font(.panel(.callout))
      }
      TypeNoteView(row: row)
    }
  }
}

// MARK: - Shared scene resources

/// A scene cannot play until Wallpaper Engine's shared resources are installed: the one-time setup,
/// offered as the notice's own button, or their download when it is already under way. The
/// Installed inspector and the Workshop's show the same notice.
struct SceneResourcesNotice: View {
  @Environment(PanelController.self) private var controller

  var body: some View {
    InspectorNotice(tone: .warning) {
      Text("Shared scene resources are required before playback.")
      if controller.sceneResourcesArePending {
        Button("Show in downloads") { controller.downloads.showDownloads() }
          .buttonStyle(.panelLink)
      } else {
        Button {
          controller.downloads.requestSceneAssets()
        } label: {
          Label("Get shared resources", systemImage: "shippingbox")
        }
        .buttonStyle(.panelPrimary(size: .compact))
        .disabled(controller.isBusy(DownloadsModel.sceneAssetsKey))
      }
    }
    .accessibilityElement(children: .contain)
  }
}

// MARK: - Update

struct UpdateNoticeView: View {
  let id: String
  let notice: WorkshopUpdateNotice

  @Environment(PanelController.self) private var controller

  var body: some View {
    let message = notice.message()
    let updateKey = PanelActionCoordinator.key("workshopUpdate", id: id)
    InspectorNotice(systemImage: "arrow.down.circle.fill") {
      Text(verbatim: message).textSelection(.enabled)
      switch notice.action {
      case .showInDownloads:
        Button("Show in downloads") { controller.downloads.showDownloads() }
          .buttonStyle(.panelLink)
      case .continueSetup:
        Button {
          controller.downloads.openDialog(for: controller.downloadRequestRow(for: id)?.id ?? id)
        } label: {
          Label("Continue setup", systemImage: "checkmark.shield")
        }
        .buttonStyle(.panelPrimary(size: .compact))
      case .update, .resume:
        let dismissKey = PanelActionCoordinator.key("workshopDismissUpdate", id: id)
        TagFlow(spacing: 8) {
          Button {
            controller.launch(updateKey) { try await controller.updateWorkshopItem(id: id) }
          } label: {
            Label {
              Text(verbatim: notice.action.title)
            } icon: {
              Image(systemName: notice.action == .resume ? DownloadRowAction.resume.systemImage : "arrow.down.circle")
            }
          }
          .buttonStyle(.panelPrimary(size: .compact))
          .disabled(controller.isBusy(updateKey))
          if notice.canDismiss {
            Button("Skip this update") {
              controller.launch(dismissKey) { try await controller.dismissWorkshopUpdate(id: id) }
            }
            .buttonStyle(.panelSecondary(size: .compact))
            .disabled(controller.isBusy(dismissKey))
            .accessibilityIdentifier("inspector.workshopUpdateDismiss")
          }
        }
      }
      if let changelogURL = notice.changelogURL {
        Button {
          ExternalLink.open(changelogURL)
        } label: {
          Label("View change notes", systemImage: "arrow.up.right.square")
            .labelStyle(.panelLinkRow)
        }
        .buttonStyle(.panelLink)
        .accessibilityIdentifier("inspector.workshopUpdateChangelog")
      }
    }
    .accessibilityElement(children: .contain)
    .announcing(message)
  }
}

// MARK: - Failure

struct FailureNoticeView: View {
  let row: LibraryRow
  let failure: String

  @Environment(PanelController.self) private var controller

  var body: some View {
    InspectorNotice(tone: .error) {
      Text(verbatim: failure).textSelection(.enabled)
      if case .failure = controller.inspectorIssueReport(for: row),
        let url = controller.issueReportURL(for: row.id, failure: failure)
      {
        Button {
          ExternalLink.open(url)
        } label: {
          Label("Report this problem on GitHub", systemImage: "exclamationmark.bubble")
            .labelStyle(.panelLinkRow)
        }
        .buttonStyle(.panelLink)
      }
    }
    .accessibilityElement(children: .contain)
  }
}

// MARK: - Host status

/// What the host reports for the wallpaper on one display: loading, ready, or failed with the
/// reason in the host's own words (text, never markup) and a Retry where one is possible.
struct HostStatusView: View {
  let row: HostStateRow

  @Environment(PanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  var body: some View {
    // The short name the rest of the inspector uses, not the system's title with its numbers.
    let displays = controller.targetDisplays
    let shown = displays.first { $0.title == row.displayTitle }
    let headline = InspectorWording.hostStatus(row, displayName: shown?.shortLabel(among: displays))
    let retryKey = PanelActionCoordinator.key(
      "retryHostWallpaper", id: row.wallpaperID, displayID: String(row.displayID))
    InspectorNotice(
      tone: row.phase == .failed ? .error : row.hasAudioWarning ? .warning : .info,
      systemImage: row.hasAudioWarning ? "speaker.slash.fill" :
        row.phase == .ready ? "checkmark.circle.fill" : row.phase == .failed ? nil : "hourglass"
    ) {
      Text(verbatim: headline).fontWeight(.semibold).textSelection(.enabled)
      if let message = row.message, !message.isEmpty {
        Text(verbatim: message).textSelection(.enabled)
      }
      if row.canRetry {
        Button {
          controller.launch(retryKey) {
            try await controller.retryHostWallpaper(row.wallpaperID, on: row.displayID)
          }
        } label: {
          Label("Retry wallpaper", systemImage: "arrow.clockwise")
        }
        .buttonStyle(.panelLink)
        .disabled(controller.isBusy(retryKey))
      }
    }
    .accessibilityElement(children: .contain)
    .announcing(headline)
  }
}

// MARK: - The wallpaper's type

/// What someone has to know about the wallpaper's type, when there is something: a video that plays
/// needs no sentence. The Workshop or pixiv page and the problem report are in the More menu
/// (`WallpaperActionItems`); a failure keeps its report link beside its message.
struct TypeNoteView: View {
  let row: LibraryRow

  var body: some View {
    switch InspectorPolicy.kindNote(for: row) {
    case .pixivStill:
      InspectorNote("A still illustration saved from pixiv. Choose how it fits the screen under Image fit.")
    case .importedStill:
      InspectorNote("A still image imported from your Mac. Choose how it fits the screen under Image fit.")
    case .scene: InspectorNote("Scene renderer is experimental.")
    case .video: EmptyView()
    case .web:
      InspectorNote(
        "Runs in a built-in web view. Mouse input and audio response reach the page; keyboard input does not."
      )
    case .unsupported: InspectorNote("This wallpaper type is not supported.")
    }
  }
}
