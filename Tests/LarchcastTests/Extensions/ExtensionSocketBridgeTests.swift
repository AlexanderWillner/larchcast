import Darwin
import Foundation
import Synchronization
import Testing

@testable import Larchcast

struct ExtensionSocketBridgeTests {
    @Test func openSendReceiveAndHalfCloseOverLoopback() async throws {
        try await withEchoServer { port in
            let bridge = ExtensionSocketBridge()
            let opened = try await bridge.perform(
                method: "open",
                arguments: [.object(["host": .string("127.0.0.1"), "port": .number(Double(port))])])
            let fields = try #require(opened as? [String: Any])
            let id = try #require(fields["id"] as? Int)
            #expect(fields["address"] as? String == "127.0.0.1")
            #expect(fields["family"] as? String == "IPv4")
            #expect(fields["port"] as? Int == port)

            _ = try await bridge.perform(
                method: "send",
                arguments: [
                    .object([
                        "id": .number(Double(id)), "base64": .string(Data("ping".utf8).base64EncodedString()),
                    ])
                ])
            let echoed = try await bridge.perform(method: "receive", arguments: [.number(Double(id))])
            let chunk = try #require((echoed as? [String: Any])?["base64"] as? String)
            #expect(Data(base64Encoded: chunk) == Data("ping".utf8))

            _ = try await bridge.perform(
                method: "send",
                arguments: [.object(["id": .number(Double(id)), "base64": .string(""), "end": .bool(true)])])
            let last = try await bridge.perform(method: "receive", arguments: [.number(Double(id))])
            #expect((last as? [String: Any])?["end"] as? Bool == true)

            _ = try await bridge.perform(
                method: "close", arguments: [.object(["id": .number(Double(id))])])
        }
    }

    @Test func refusedPortReportsConnectionRefused() async throws {
        let bridge = ExtensionSocketBridge()
        let result = try await bridge.perform(
            method: "open",
            arguments: [.object(["host": .string("127.0.0.1"), "port": .number(1)])])
        let fields = try #require(result as? [String: Any])
        #expect(fields["code"] as? String == "ECONNREFUSED")
        #expect(fields["syscall"] as? String == "connect")
        #expect((fields["error"] as? String)?.contains("ECONNREFUSED") == true)
    }

    @Test func unknownHostReportsNotFound() async throws {
        let bridge = ExtensionSocketBridge()
        let result = try await bridge.perform(
            method: "open",
            arguments: [.object(["host": .string("missing.invalid"), "port": .number(80)])])
        let fields = try #require(result as? [String: Any])
        #expect(fields["code"] as? String == "ENOTFOUND")
        #expect(fields["syscall"] as? String == "getaddrinfo")
    }

    @Test func localhostFallsBackToTheIPv4EchoServer() async throws {
        try await withEchoServer { port in
            let bridge = ExtensionSocketBridge()
            let opened = try await bridge.perform(
                method: "open",
                arguments: [.object(["host": .string("localhost"), "port": .number(Double(port))])])
            let fields = try #require(opened as? [String: Any])
            let id = try #require(fields["id"] as? Int)
            #expect(fields["address"] as? String == "127.0.0.1")
            _ = try await bridge.perform(
                method: "close", arguments: [.object(["id": .number(Double(id))])])
        }
    }

    @Test func badPortReportsBadPortCode() async throws {
        let bridge = ExtensionSocketBridge()
        for port in [-1, 65536] {
            let result = try await bridge.perform(
                method: "open",
                arguments: [.object(["host": .string("127.0.0.1"), "port": .number(Double(port))])])
            let fields = try #require(result as? [String: Any])
            #expect(fields["code"] as? String == "ERR_SOCKET_BAD_PORT")
            #expect(fields["error"] as? String == "Port should be >= 0 and < 65536.")
        }
    }

    @Test func closedSocketOperationsThrowClosed() async throws {
        try await withEchoServer { port in
            let bridge = ExtensionSocketBridge()
            let opened = try await bridge.perform(
                method: "open",
                arguments: [.object(["host": .string("127.0.0.1"), "port": .number(Double(port))])])
            let id = try #require((opened as? [String: Any])?["id"] as? Int)
            _ = try await bridge.perform(
                method: "close", arguments: [.object(["id": .number(Double(id))])])

            let receiveError = await #expect(throws: ExtensionSocketBridge.SocketError.self) {
                _ = try await bridge.perform(method: "receive", arguments: [.number(Double(id))])
            }
            #expect(receiveError?.localizedDescription == "The socket is closed.")

            let sendError = await #expect(throws: ExtensionSocketBridge.SocketError.self) {
                _ = try await bridge.perform(
                    method: "send",
                    arguments: [.object(["id": .number(Double(id)), "base64": .string("")])])
            }
            #expect(sendError?.localizedDescription == "The socket is closed.")

            let unknownError = await #expect(throws: ExtensionSocketBridge.SocketError.self) {
                _ = try await bridge.perform(method: "listen", arguments: [])
            }
            #expect(unknownError?.localizedDescription == "Unknown host call 'socket.listen'.")
        }
    }

    @Test func closeAllAbortsOpenSocketsAndLaterSessionsOpen() async throws {
        try await withEchoServer { port in
            let bridge = ExtensionSocketBridge()
            let opened = try await bridge.perform(
                method: "open",
                arguments: [.object(["host": .string("127.0.0.1"), "port": .number(Double(port))])])
            let id = try #require((opened as? [String: Any])?["id"] as? Int)

            bridge.closeAll()
            await #expect(throws: ExtensionSocketBridge.SocketError.self) {
                _ = try await bridge.perform(method: "receive", arguments: [.number(Double(id))])
            }

            let reopened = try await bridge.perform(
                method: "open",
                arguments: [.object(["host": .string("127.0.0.1"), "port": .number(Double(port))])])
            let reopenedID = try #require((reopened as? [String: Any])?["id"] as? Int)
            #expect(reopenedID != id)
            _ = try await bridge.perform(
                method: "close", arguments: [.object(["id": .number(Double(reopenedID))])])
        }
    }
}

private func withEchoServer<T: Sendable>(_ body: (Int) async throws -> T) async throws -> T {
    let server = EchoServer()
    await server.start()
    do {
        let result = try await body(server.port)
        await server.stop()
        return result
    } catch {
        await server.stop()
        throw error
    }
}

/// A loopback echo server on an ephemeral port, speaking raw POSIX so tests need no harness.
private final class EchoServer: Sendable {
    private let listener = Mutex<Int32>(-1)
    private let portBox = Mutex(0)
    var port: Int { portBox.withLock { $0 } }

    func start() async {
        let fd = Darwin.socket(AF_INET, SOCK_STREAM, 0)
        guard fd >= 0 else { return }
        var reuse: Int32 = 1
        _ = setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = 0
        address.sin_addr.s_addr = INADDR_LOOPBACK.bigEndian
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                Darwin.bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard bound == 0, Darwin.listen(fd, 8) == 0 else {
            Darwin.close(fd)
            return
        }
        var boundAddress = sockaddr_in()
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        withUnsafeMutablePointer(to: &boundAddress) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                _ = getsockname(fd, $0, &length)
            }
        }
        portBox.withLock { $0 = Int(CFSwapInt16BigToHost(boundAddress.sin_port)) }
        listener.withLock { $0 = fd }
        Task.detached { [weak self] in self?.acceptLoop(fd: fd) }
    }

    func stop() async {
        let fd = listener.withLock { value -> Int32 in
            defer { value = -1 }
            return value
        }
        if fd >= 0 {
            Darwin.shutdown(fd, SHUT_RDWR)
            Darwin.close(fd)
        }
    }

    private func acceptLoop(fd: Int32) {
        while true {
            let peer = Darwin.accept(fd, nil, nil)
            if peer < 0 { return }
            Task.detached { Self.echo(peer: peer) }
        }
    }

    private static func echo(peer: Int32) {
        defer { Darwin.close(peer) }
        var buffer = [UInt8](repeating: 0, count: 4096)
        while true {
            let count = Darwin.recv(peer, &buffer, buffer.count, 0)
            if count <= 0 { return }
            var sent = 0
            while sent < count {
                let step = buffer.withUnsafeBytes {
                    Darwin.send(peer, $0.baseAddress!.advanced(by: sent), count - sent, 0)
                }
                if step <= 0 { return }
                sent += step
            }
        }
    }
}
