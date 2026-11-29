import Foundation

/// A media file the project uses. The file itself lives in the media library folder under
/// `storedFilename`; the project only keeps this reference.
public struct MediaAsset: Identifiable, Codable, Hashable, Sendable {
    public enum Kind: String, Codable, Hashable, Sendable {
        case image
        case video
        /// Music and sound for audio cues and soundtracks, never a background.
        case audio
    }

    public let id: UUID
    public var kind: Kind
    /// The name of the file the operator imported, for display.
    public var originalFilename: String
    /// The name of the copy inside the media library folder.
    public var storedFilename: String
    /// 0 for audio.
    public var pixelWidth: Int
    public var pixelHeight: Int
    public var importedAt: Date
    /// Seconds, for videos and audio.
    public var duration: Double?
    /// For a page of an imported PDF (a picture of it): which PDF, and which page. The media bin keeps a PDF's pages
    /// together as one item. Nil for everything else. Older versions ignore it and list the pages as pictures.
    public var page: DocumentPage?

    public init(
        id: UUID = UUID(),
        kind: Kind = .image,
        originalFilename: String,
        storedFilename: String,
        pixelWidth: Int,
        pixelHeight: Int,
        importedAt: Date = .now,
        duration: Double? = nil,
        page: DocumentPage? = nil
    ) {
        self.id = id
        self.kind = kind
        self.originalFilename = originalFilename
        self.storedFilename = storedFilename
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.importedAt = importedAt
        self.duration = duration
        self.page = page
    }
}

/// Where a picture came from when it's a page of a PDF.
public struct DocumentPage: Codable, Hashable, Sendable {
    /// Shared by every page of one imported PDF.
    public var documentID: UUID
    /// The PDF's name without its extension, for the media bin: "Sermon".
    public var documentName: String
    /// 1 for the first page.
    public var number: Int

    public init(documentID: UUID, documentName: String, number: Int) {
        self.documentID = documentID
        self.documentName = documentName
        self.number = number
    }
}
