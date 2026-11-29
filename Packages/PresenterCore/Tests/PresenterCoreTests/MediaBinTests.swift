import XCTest
@testable import PresenterCore

@MainActor
final class MediaBinTests: XCTestCase {
    private func page(_ number: Int, of documentID: UUID, _ name: String = "Sermon") -> MediaAsset {
        MediaAsset(originalFilename: "\(name) page \(number).png", storedFilename: "\(UUID().uuidString).png", pixelWidth: 1527, pixelHeight: 1976,
                   page: DocumentPage(documentID: documentID, documentName: name, number: number))
    }

    func testAPDFsPagesAreOneItemWhereItsFirstPageIs() {
        let sermon = UUID(), notices = UUID()
        let photo = MediaAsset(originalFilename: "Cross.jpg", storedFilename: "a.jpg", pixelWidth: 1920, pixelHeight: 1080)
        let video = MediaAsset(kind: .video, originalFilename: "Loop.mov", storedFilename: "b.mov", pixelWidth: 1920, pixelHeight: 1080, duration: 10)
        // Out of order on purpose: the bin lists pages by number.
        let assets = [photo, page(2, of: sermon), page(1, of: sermon), video, page(1, of: notices, "Notices"), page(3, of: sermon)]

        let entries = MediaBinEntry.entries(for: assets)
        XCTAssertEqual(entries.map(\.id), [photo.id, sermon, video.id, notices])
        guard case .document(_, let name, let pages) = entries[1] else { return XCTFail("The sermon isn't one item") }
        XCTAssertEqual(name, "Sermon")
        XCTAssertEqual(pages.map { $0.page?.number }, [1, 2, 3])
    }

    func testAPageFitsTheScreenAndOtherPicturesFillIt() {
        let sheet = page(1, of: UUID())
        XCTAssertEqual(sheet.background, .image(ImageBackground(assetID: sheet.id, scaling: .fit)))
        let photo = MediaAsset(originalFilename: "Cross.jpg", storedFilename: "a.jpg", pixelWidth: 1920, pixelHeight: 1080)
        XCTAssertEqual(photo.background, .image(ImageBackground(assetID: photo.id, scaling: .fill)))
        XCTAssertNil(MediaAsset(kind: .audio, originalFilename: "Song.m4a", storedFilename: "c.m4a", pixelWidth: 0, pixelHeight: 0).background)
    }

    func testDeletingAPDFRemovesAllItsPagesAsOneUndo() {
        let c = PresentationCoordinator(project: ProjectDocument(name: "T"))
        let sermon = UUID()
        let pages = (1...3).map { page($0, of: sermon) }
        pages.forEach { c.addMediaAsset($0) }

        XCTAssertEqual(c.removeMediaAssets(pages.map(\.id)), .applied)
        XCTAssertTrue(c.project.mediaAssets.isEmpty)
        c.undo()
        XCTAssertEqual(c.project.mediaAssets.map(\.id), pages.map(\.id))
        XCTAssertEqual(c.removeMediaAssets([pages[0].id, UUID()]), .rejected(.unknownMediaAsset))
        XCTAssertEqual(c.project.mediaAssets.count, 3, "Nothing is deleted when one isn't there")
    }

    func testAPageKeepsWhereItCameFromInTheProjectFile() throws {
        let sheet = page(2, of: UUID())
        let decoded = try JSONDecoder().decode(MediaAsset.self, from: JSONEncoder().encode(sheet))
        XCTAssertEqual(decoded.page, sheet.page)
        // A picture saved before PDFs went to the bin has no page.
        let old = #"{"id":"\#(UUID().uuidString)","kind":"image","originalFilename":"a.png","storedFilename":"a.png","pixelWidth":1,"pixelHeight":1,"importedAt":0}"#
        XCTAssertNil(try JSONDecoder().decode(MediaAsset.self, from: Data(old.utf8)).page)
    }
}
