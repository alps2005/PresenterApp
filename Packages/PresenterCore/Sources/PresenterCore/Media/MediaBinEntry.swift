import Foundation

/// One item in a media bin: a picture or video, or an imported PDF with its pages kept together, which the bin shows
/// as one item that opens to list them.
public enum MediaBinEntry: Identifiable, Hashable, Sendable {
    case asset(MediaAsset)
    /// A PDF: `id` is its `DocumentPage.documentID`, and its pages come in page order.
    case document(id: UUID, name: String, pages: [MediaAsset])

    public var id: UUID {
        switch self {
        case .asset(let asset): asset.id
        case .document(let id, _, _): id
        }
    }

    /// The bin's items for `assets`, in their order: each PDF where its first page comes, with all of its pages.
    public static func entries(for assets: [MediaAsset]) -> [MediaBinEntry] {
        var pages: [UUID: [MediaAsset]] = [:]
        for asset in assets {
            if let page = asset.page { pages[page.documentID, default: []].append(asset) }
        }
        var listed: Set<UUID> = []
        return assets.compactMap { asset in
            guard let page = asset.page else { return .asset(asset) }
            guard listed.insert(page.documentID).inserted else { return nil }
            let sorted = (pages[page.documentID] ?? []).sorted { ($0.page?.number ?? 0) < ($1.page?.number ?? 0) }
            return .document(id: page.documentID, name: page.documentName, pages: sorted)
        }
    }
}

extension MediaAsset {
    /// What clicking it in the media bin shows on the audience output, behind the words. A PDF's page fits the screen
    /// whole, over black, as paper does; other pictures and videos fill it. Nil for audio, which isn't a background.
    public var background: SlideBackground? {
        switch kind {
        case .image: .image(ImageBackground(assetID: id, scaling: page == nil ? .fill : .fit))
        case .video: .video(VideoBackground(assetID: id))
        case .audio: nil
        }
    }
}
