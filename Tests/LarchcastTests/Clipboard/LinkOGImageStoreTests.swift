import Foundation
import Testing

@testable import Larchcast

@Suite(.timeLimit(.minutes(1)))
@MainActor
struct LinkOGImageStoreTests {
    @Test func previewRendersFromLocalStubAndCachesInMemoryThenDisk() async throws {
        let stub = try await OGStub()
        let scratch = try ScratchDirectory("link-og-store")
        let store = LinkOGImageStore(
            directory: scratch.url.appending(path: "cache", directoryHint: .isDirectory))
        #expect(store.session.configuration.urlCache == nil)

        let page = URL(string: stub.base + "/page")!
        let first = await store.loadAsync(page, maxPixel: 900)
        #expect(first.metadata?.title == "Larchcast Stub & Friends")
        #expect(first.metadata?.description == "A local preview")
        #expect(first.metadata?.imageURL == URL(string: stub.base + "/og-image.png"))
        #expect(first.image != nil)
        #expect(try await stub.requestCount() == 2)
        #expect(store.cachedMetadata(page)?.title == "Larchcast Stub & Friends")
        #expect(store.cached(page, maxPixel: 900) != nil)

        let warm = await store.loadAsync(page, maxPixel: 900)
        #expect(warm.image != nil)
        #expect(try await stub.requestCount() == 2)

        let reopened = LinkOGImageStore(
            directory: scratch.url.appending(path: "cache", directoryHint: .isDirectory))
        #expect(reopened.cachedMetadata(page)?.title == "Larchcast Stub & Friends")
        let fromDisk = await reopened.loadAsync(page, maxPixel: 900)
        #expect(fromDisk.image != nil)
        #expect(reopened.cached(page, maxPixel: 900) != nil)
        #expect(try await stub.requestCount() == 2)

        let rowTile = await reopened.loadAsync(page, maxPixel: 64)
        #expect(rowTile.image != nil)
        reopened.purgePreviews()
        #expect(reopened.cached(page, maxPixel: 900) == nil)
        #expect(reopened.cached(page, maxPixel: 64) != nil)
    }

    @Test func directImageAndMetadataOnlyPageAvoidUnneededImageFetches() async throws {
        let stub = try await OGStub()
        let scratch = try ScratchDirectory("link-og-store-pages")
        let store = LinkOGImageStore(
            directory: scratch.url.appending(path: "cache", directoryHint: .isDirectory))

        let direct = URL(string: stub.base + "/direct.png")!
        let directResult = await store.loadAsync(direct, maxPixel: 128)
        #expect(directResult.metadata?.title == "direct.png")
        #expect(directResult.image != nil)

        let page = URL(string: stub.base + "/page-no-image")!
        let before = try await stub.requestCount()
        let metadata = await store.loadMetadataAsync(page)
        #expect(metadata?.title == "No Picture")
        #expect(metadata?.description == "Just words")
        #expect(metadata?.imageURL == nil)
        #expect(try await stub.requestCount() == before + 1)

        let missing = URL(string: stub.base + "/missing")!
        let none = await store.loadAsync(missing, maxPixel: 128)
        #expect(none.image == nil)
        #expect(none.metadata == nil)
        #expect(store.cachedMetadata(missing) == nil)
    }
}

@MainActor
private final class OGStub {
    let base: String
    private let process = Process()
    /// The stub exits when this closes, so a test host that dies takes the stub with it.
    private let input = Pipe()

    init() async throws {
        let node = try #require(await ExecutableLocator.locate("node"), "the stub needs Node")
        let output = Pipe()
        process.executableURL = node
        process.arguments = [try Fixture.url("Clipboard/og-stub.js").path]
        process.standardInput = input
        process.standardOutput = output
        try process.run()
        var lines = output.fileHandleForReading.bytes.lines.makeAsyncIterator()
        let ready = try #require(try await lines.next(), "the stub announces its port")
        let port = try #require(ready.split(separator: " ").last.flatMap { Int($0) })
        base = "http://127.0.0.1:\(port)"
    }

    isolated deinit {
        process.terminate()
    }

    func requestCount() async throws -> Int {
        let (data, _) = try await URLSession.shared.data(from: URL(string: base + "/counts")!)
        struct Counts: Decodable { let requests: Int }
        return try JSONDecoder().decode(Counts.self, from: data).requests
    }
}
