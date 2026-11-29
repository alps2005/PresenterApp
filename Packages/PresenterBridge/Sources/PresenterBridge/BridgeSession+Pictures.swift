import Foundation
import PresenterCore

// Pictures for the Windows app: a PDF's pages, rendered to PNG files by the app (Windows.Data.Pdf), come in as a
// presentation with one picture per slide, filling the screen over black, as the Mac app's File › Import PDF… does.
extension BridgeSession {
    /// Copies the pictures at `paths` into `Media/`, in order, and adds them to the library and the open show as one
    /// presentation named `title`, selected. All or nothing: if one picture can't be read, none are kept.
    func addPictures(at paths: [String], title: String) throws -> BridgeReply {
        guard !paths.isEmpty else { throw BridgeError(Localization.text("That PDF has no pages.")) }
        let store = MediaStore(directory: mediaDirectory, probe: PNGProbe())
        var assets: [MediaAsset] = []
        for path in paths {
            do {
                assets.append(try store.importImage(at: URL(fileURLWithPath: path)))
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
        guard let item = coordinator.addPresentation(title: title, pictures: assets.map(\.id)) else {
            throw BridgeError(Localization.text("The pages couldn't be saved as pictures."))
        }
        return .success(["itemID": item.id.uuidString])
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
