import AppKit
import SwiftUI
import UniformTypeIdentifiers
import PresenterCore

/// Like ProPresenter's media bin: every image, video and PDF in the project. Clicking one puts it straight on the
/// audience output's background layer; the words on screen stay. A PDF is one item that opens to list its pages
/// (click it to open or close it), and each page is shown whole on the output. Right-click to use one as a slide's or
/// a presentation's background instead, or to delete it.
struct MediaBin: View {
    let coordinator: PresentationCoordinator
    @Environment(MediaLibrary.self) private var mediaLibrary
    @Environment(OperatorUIState.self) private var ui
    @State private var isImporting = false
    @State private var importErrors: [String] = []
    @State private var pendingDeletion: Deletion?

    /// Header, one row of 160 × 90 tiles with their names, and the panel padding.
    static let height: CGFloat = 180

    /// What a Delete… asks about: one file, or a PDF with all its pages.
    private struct Deletion {
        var name: String
        var assets: [MediaAsset]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            PanelHeader(title: String(localized: "Media")) {
                if isImporting { ProgressView().controlSize(.small) }
                Button {
                    importMedia()
                } label: {
                    Label("Import…", systemImage: "plus")
                }
                .disabled(isImporting)
            }
            if !importErrors.isEmpty {
                WarningLabel(importErrors.joined(separator: " "))
                    .lineLimit(2)
            }
            if entries.isEmpty {
                Text("Import images, videos and PDFs. Click one to show it on screen, behind the words.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: Spacing.md) {
                        ForEach(entries) { entry in
                            switch entry {
                            case .asset(let asset): tile(asset, name: asset.originalFilename)
                            case .document(let id, let name, let pages): document(id: id, name: name, pages: pages)
                            }
                        }
                    }
                }
            }
        }
        .padding(Spacing.lg)
        .frame(height: Self.height)
        .confirmDeletion(String(localized: "Delete “\(pendingDeletion?.name ?? "")”?"),
                         message: pendingDeletion.map(deletionMessage) ?? "",
                         of: $pendingDeletion) { deletion in
            coordinator.removeMediaAssets(deletion.assets.map(\.id))
        }
    }

    /// Images, videos and PDFs, the newest first. Audio has its own bin.
    private var entries: [MediaBinEntry] {
        MediaBinEntry.entries(for: coordinator.project.mediaAssets.filter { $0.kind != .audio }).reversed()
    }

    /// Names what loses the file, so the operator knows which slides change.
    private func deletionMessage(for deletion: Deletion) -> String {
        let ids = deletion.assets.map(\.id)
        let presentations = Set(ids.flatMap { coordinator.project.presentationsUsing(asset: $0).map(\.id) })
        let titles = coordinator.project.presentations.filter { presentations.contains($0.id) }
            .map { $0.title.isEmpty ? String(localized: "Untitled") : $0.title }
        let themeCount = Set(ids.flatMap { coordinator.project.themesUsing(asset: $0).map(\.id) }).count
        var users = titles.count > 3 ? Array(titles.prefix(2)) + ["\(titles.count - 2) other presentations"] : titles
        if themeCount > 0 { users.append(themeCount == 1 ? "1 theme" : "\(themeCount) themes") }
        guard !users.isEmpty else { return String(localized: "You can undo this.") }
        let list = users.count == 1 ? users[0] : users.dropLast().joined(separator: ", ") + " and " + users.last!
        return String(localized: "Used in \(list). Those slides lose this background or image. If it's on screen, it stays until you change it. You can undo this.")
    }

    private func isLive(_ asset: MediaAsset) -> Bool {
        coordinator.state.liveBackground?.assetID == asset.id
    }

    // MARK: - PDFs

    /// A PDF: its first page with the page count, and, when open, its pages beside it on one strip.
    private func document(id: UUID, name: String, pages: [MediaAsset]) -> some View {
        let isOpen = ui.openMediaDocuments.contains(id)
        return HStack(alignment: .top, spacing: Spacing.md) {
            documentTile(id: id, name: name, pages: pages, isOpen: isOpen)
            if isOpen {
                ForEach(pages) { page in
                    tile(page, name: String(localized: "Page \(page.page?.number ?? 0)"))
                }
            }
        }
        .padding(isOpen ? Spacing.xs : 0)
        .background {
            if isOpen { RoundedRectangle(cornerRadius: Radius.card).fill(Palette.panelRaised) }
        }
    }

    private func documentTile(id: UUID, name: String, pages: [MediaAsset], isOpen: Bool) -> some View {
        let isShowingAPage = pages.contains(where: isLive)
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            ZStack {
                Color.black
                if let first = pages.first, let image = mediaLibrary.image(for: first.id) {
                    Image(decorative: image, scale: 1).resizable().aspectRatio(contentMode: .fit)
                }
                VStack {
                    Spacer()
                    HStack {
                        Image(systemName: "doc.richtext")
                        Text(pages.count == 1 ? String(localized: "1 page") : String(localized: "\(pages.count) pages"))
                        Spacer()
                    }
                    .font(.ui(.caption2).bold())
                    .foregroundStyle(.white)
                    .padding(Spacing.xs)
                    .background(.black.opacity(0.6))
                }
            }
            .frame(width: 160, height: 90)
            .tileFrame(TileState(isLive: isShowingAPage))
            .overlay(alignment: .topTrailing) {
                if isShowingAPage { StateBadge(.live).padding(Spacing.xs) }
            }
            HStack(spacing: Spacing.xs) {
                Image(systemName: isOpen ? "chevron.down" : "chevron.right")
                    .font(.ui(.caption2).bold())
                Text(name)
                    .font(.ui(.caption2))
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .frame(width: 160, alignment: .leading)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "\(name), PDF, \(pages.count) pages"))
        .accessibilityValue(isOpen ? String(localized: "Open") : String(localized: "Closed"))
        .accessibilityAddTraits(.isButton)
        .onTapGesture { toggle(id) }
        .help(isOpen ? String(localized: "Click to close this PDF. Click a page to show it on the audience output.")
                     : String(localized: "Click to open this PDF and see its pages."))
        .contextMenu {
            Button(isOpen ? String(localized: "Close") : String(localized: "Open")) { toggle(id) }
            if let first = pages.first, let background = first.background {
                Button("Show First Page on Output") { coordinator.showBackground(background) }
            }
            Divider()
            Button("Delete PDF…", role: .destructive) { pendingDeletion = Deletion(name: name, assets: pages) }
        }
    }

    private func toggle(_ documentID: UUID) {
        if ui.openMediaDocuments.remove(documentID) == nil { ui.openMediaDocuments.insert(documentID) }
    }

    // MARK: - Pictures, videos and pages

    private func tile(_ asset: MediaAsset, name: String) -> some View {
        let background = asset.background ?? .color(.black)
        let isLive = isLive(asset)
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            ZStack {
                Color.black
                if let image = mediaLibrary.image(for: asset.id) {
                    // A page is shown whole, as it is on the output; other pictures fill the tile.
                    Image(decorative: image, scale: 1).resizable().aspectRatio(contentMode: asset.page == nil ? .fill : .fit)
                } else if mediaLibrary.isMissing(asset.id) {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Palette.warning)
                        .accessibilityLabel("Missing file")
                }
                if asset.kind == .video {
                    VStack {
                        Spacer()
                        HStack {
                            Image(systemName: "film")
                            Spacer()
                            if let duration = asset.duration {
                                Text(TimeText.format(duration)).monospacedDigit()
                            }
                        }
                        .font(.ui(.caption2).bold())
                        .foregroundStyle(.white)
                        .padding(Spacing.xs)
                        .background(.black.opacity(0.5))
                    }
                }
            }
            .frame(width: 160, height: 90)
            .tileFrame(TileState(isLive: isLive))
            .overlay(alignment: .topTrailing) {
                if isLive { StateBadge(.live).padding(Spacing.xs) }
            }
            Text(name)
                .font(.ui(.caption2))
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(width: 160, alignment: .leading)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .onTapGesture { coordinator.showBackground(background) }
        .help("Click to show on the audience output, behind the words. Right-click to use as a background or delete.")
        .contextMenu {
            Button("Show on Output") { coordinator.showBackground(background) }
            Divider()
            if let cued = coordinator.state.preview, let presentation = coordinator.project.presentation(forItem: cued.itemID) {
                Button("Use as Background of the Cued Slide") {
                    coordinator.setSlideBackground(background, slideID: cued.slideID, inPresentation: presentation.id)
                }
                Button("Use as Background of “\(presentation.title)”") {
                    coordinator.setPresentationBackground(background, presentationID: presentation.id)
                }
            } else {
                Text("Cue a slide to use this as its background")
            }
            Divider()
            Button("Delete…", role: .destructive) { pendingDeletion = Deletion(name: name, assets: [asset]) }
        }
    }

    // MARK: - Importing

    private func importMedia() {
        let urls = MediaPanel.choose([.image, .movie, .pdf], multiple: true,
                                     message: String(localized: "Choose images, videos and PDFs to add to the media bin"))
        guard !urls.isEmpty else { return }
        isImporting = true
        importErrors = []
        Task {
            defer { isImporting = false }
            for url in urls {
                let type = UTType(filenameExtension: url.pathExtension)
                do {
                    if type?.conforms(to: .pdf) == true {
                        let pages = try await mediaLibrary.importPDF(at: url)
                        for page in pages { coordinator.addMediaAsset(page) }
                        if let documentID = pages.first?.page?.documentID { ui.openMediaDocuments.insert(documentID) }
                    } else {
                        let isMovie = type?.conforms(to: .movie) ?? false
                        let asset = isMovie ? try await mediaLibrary.importVideo(at: url) : try await mediaLibrary.importImage(at: url)
                        coordinator.addMediaAsset(asset)
                    }
                } catch {
                    importErrors.append(String(localized: "Couldn't import \(url.lastPathComponent)."))
                }
            }
        }
    }
}
