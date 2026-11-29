import Foundation
import PresenterCore

// The media library for the Windows app, as the Mac app's media bin has it: pictures and videos (from a project made on
// a Mac), and PDFs, each kept as one item that opens to list its pages. The app draws a PDF's pages to PNG files
// (Windows.Data.Pdf); clicking a page shows it on the audience output, behind the words.
extension BridgeSession {
    /// Copies a PDF's pages, drawn as pictures at `paths` in page order, into `Media/` as one PDF named `name`. No
    /// presentation is made. All or nothing: if one picture can't be read, none are kept. Answers the PDF's `documentID`.
    func importPDF(pages paths: [String], name: String) throws -> BridgeReply {
        guard !paths.isEmpty else { throw BridgeError(Localization.text("That PDF has no pages.")) }
        let store = MediaStore(directory: mediaDirectory, probe: PNGProbe())
        let documentID = UUID()
        var assets: [MediaAsset] = []
        for (index, path) in paths.enumerated() {
            do {
                var asset = try store.importImage(at: URL(fileURLWithPath: path))
                asset.page = DocumentPage(documentID: documentID, documentName: name, number: index + 1)
                assets.append(asset)
            } catch {
                for asset in assets { try? FileManager.default.removeItem(at: store.url(for: asset)) }
                let message = switch error {
                case MediaImportError.unreadableImage:
                    Localization.text("“{0}” isn't a picture Presenter can read.", URL(fileURLWithPath: path).lastPathComponent)
                default: Localization.text("The pages couldn't be saved as pictures.")
                }
                throw BridgeError(message)
            }
        }
        for asset in assets { coordinator.addMediaAsset(asset) }
        return .success(["documentID": documentID.uuidString])
    }

    /// Shows a picture, a video's first frame or a PDF's page on the audience output, behind the words.
    func showMedia(_ assetID: UUID) throws -> BridgeReply {
        guard let background = coordinator.project.asset(withID: assetID)?.background else {
            throw BridgeError(CommandRejection.unknownMediaAsset.message)
        }
        switch coordinator.showBackground(background) {
        case .applied: return .success()
        case .rejected(let rejection): throw BridgeError(rejection.message)
        }
    }
}

/// Reads a PNG's width and height from its header, for the pictures the Windows app makes from a PDF's pages. The app
/// draws them with its own decoder; nothing else is checked here, and videos and sound aren't pictures.
struct PNGProbe: MediaProbe {
    func imageSize(at url: URL) -> (width: Int, height: Int)? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }
        guard let header = try? handle.read(upToCount: 24) else { return nil }
        return Self.size(ofPNG: header)
    }

    /// The size in a PNG's IHDR chunk, which always comes first: 8 signature bytes, a length, "IHDR", then the width and
    /// height as big-endian 32-bit numbers.
    static func size(ofPNG header: Data) -> (width: Int, height: Int)? {
        let bytes = [UInt8](header)
        let signature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
        guard bytes.count >= 24, Array(bytes[0..<8]) == signature, Array(bytes[12..<16]) == Array("IHDR".utf8) else { return nil }
        let number = { (start: Int) in bytes[start..<start + 4].reduce(0) { $0 << 8 | Int($1) } }
        let width = number(16), height = number(20)
        guard width > 0, height > 0 else { return nil }
        return (width, height)
    }

    func video(at url: URL) async -> (width: Int, height: Int, duration: Double)? { nil }

    func audioDuration(at url: URL) async -> Double? { nil }
}
