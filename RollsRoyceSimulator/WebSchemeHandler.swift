import Foundation
import WebKit

/// Serves the bundled www/ folder through rrsim://localhost/...
///
/// A custom scheme (rather than file://) gives the page a stable
/// origin, which is what makes localStorage persist between launches
/// and keeps the save-image canvas readable. Everything is read from
/// the app bundle; the app needs no network at all.
final class WebSchemeHandler: NSObject, WKURLSchemeHandler {
    static let scheme = "rrsim"

    private let rootURL = Bundle.main.url(
        forResource: "www", withExtension: nil)

    func webView(
        _ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask
    ) {
        guard let url = urlSchemeTask.request.url, let rootURL = rootURL
        else {
            urlSchemeTask.didFailWithError(URLError(.badURL))
            return
        }
        var path = url.path
        if path.isEmpty || path == "/" {
            path = "/index.html"
        }
        let relative = String(path.drop(while: { $0 == "/" }))
        // Resolve inside www/ only (no directory traversal).
        let fileURL = rootURL.appendingPathComponent(relative)
            .standardizedFileURL
        guard fileURL.path.hasPrefix(rootURL.standardizedFileURL.path),
            let data = try? Data(contentsOf: fileURL)
        else {
            respond(
                urlSchemeTask, url: url, status: 404,
                mime: "text/plain; charset=utf-8",
                data: Data("Not found".utf8))
            return
        }
        respond(
            urlSchemeTask, url: url, status: 200,
            mime: Self.mimeType(for: fileURL.pathExtension), data: data)
    }

    func webView(
        _ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask
    ) {}

    private func respond(
        _ task: WKURLSchemeTask, url: URL, status: Int, mime: String,
        data: Data
    ) {
        guard
            let response = HTTPURLResponse(
                url: url, statusCode: status, httpVersion: "HTTP/1.1",
                headerFields: [
                    "Content-Type": mime,
                    "Content-Length": "\(data.count)",
                    "Cache-Control": "no-cache",
                ])
        else {
            task.didFailWithError(URLError(.badServerResponse))
            return
        }
        task.didReceive(response)
        task.didReceive(data)
        task.didFinish()
    }

    private static func mimeType(for ext: String) -> String {
        switch ext.lowercased() {
        case "html": return "text/html; charset=utf-8"
        case "js": return "text/javascript; charset=utf-8"
        case "css": return "text/css; charset=utf-8"
        case "json": return "application/json"
        case "jpg", "jpeg": return "image/jpeg"
        case "png": return "image/png"
        case "svg": return "image/svg+xml"
        case "woff2": return "font/woff2"
        case "ico": return "image/x-icon"
        default: return "application/octet-stream"
        }
    }
}
