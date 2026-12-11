import Photos
import UIKit
import WebKit

/// Full-screen WKWebView shell for the simulator's local web bundle
/// (www/). The page is served through a custom URL scheme
/// (rrsim://localhost/) instead of file:// so it gets a stable
/// origin: localStorage (vehicles, settings, uploaded images)
/// persists between launches, and the exported PNG canvas is never
/// tainted by file-origin restrictions.
///
/// "保存当前画面" in the web interface posts the PNG here through the
/// `saveImage` message handler; it is written to the photo album
/// with its exact bytes preserved, and the result is reported back
/// through `window.__rrSaveImageResult(ok)`.
final class ViewController: UIViewController, WKScriptMessageHandler {
    private var webView: WKWebView!
    private let schemeHandler = WebSchemeHandler()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        let configuration = WKWebViewConfiguration()
        configuration.setURLSchemeHandler(
            schemeHandler, forURLScheme: WebSchemeHandler.scheme)
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        // Weak proxy: WKUserContentController retains its handlers, and
        // the web view is owned by this controller.
        configuration.userContentController.add(
            WeakScriptMessageHandler(delegate: self), name: "saveImage")

        webView = WKWebView(frame: view.bounds, configuration: configuration)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.backgroundColor = .black
        webView.isOpaque = false
        webView.scrollView.backgroundColor = .black
        webView.scrollView.bounces = false
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(webView)

        if let url = URL(
            string: "\(WebSchemeHandler.scheme)://localhost/index.html")
        {
            webView.load(URLRequest(url: url))
        }
    }

    // The Duo frame draws its own status cluster on the right edge,
    // so the system status bar stays hidden and the app is portrait.
    override var prefersStatusBarHidden: Bool { true }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }

    override var preferredInterfaceOrientationForPresentation:
        UIInterfaceOrientation
    {
        .portrait
    }

    // MARK: - Save image bridge

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        guard message.name == "saveImage",
            let body = message.body as? [String: Any],
            let base64 = body["base64"] as? String,
            let data = Data(base64Encoded: base64)
        else {
            replySaveResult(false)
            return
        }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { [weak self] status in
            guard status == .authorized || status == .limited else {
                self?.replySaveResult(false)
                return
            }
            PHPhotoLibrary.shared().performChanges({
                // addResource keeps the PNG bytes exactly as exported
                // (no re-encode), so the saved image stays flawless
                // when zoomed.
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, data: data, options: nil)
            }) { success, _ in
                self?.replySaveResult(success)
            }
        }
    }

    private func replySaveResult(_ ok: Bool) {
        DispatchQueue.main.async { [weak self] in
            self?.webView.evaluateJavaScript(
                "window.__rrSaveImageResult && window.__rrSaveImageResult(\(ok))",
                completionHandler: nil)
        }
    }
}

private final class WeakScriptMessageHandler: NSObject,
    WKScriptMessageHandler
{
    private weak var delegate: WKScriptMessageHandler?

    init(delegate: WKScriptMessageHandler) {
        self.delegate = delegate
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        delegate?.userContentController(
            userContentController, didReceive: message)
    }
}
