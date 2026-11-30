import SwiftUI
import WebKit

struct TKOHomeView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .white
        webView.scrollView.backgroundColor = .white
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = false

        // The project copies the four web files individually into the app
        // bundle root, so this is the primary and deterministic lookup.
        if let indexURL = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(indexURL, allowingReadAccessTo: Bundle.main.bundleURL)
        } else if let webFolder = Bundle.main.resourceURL?.appendingPathComponent("WebApp", isDirectory: true) {
            // Compatibility fallback if a build preserves the WebApp folder.
            let indexURL = webFolder.appendingPathComponent("index.html")
            if FileManager.default.fileExists(atPath: indexURL.path) {
                webView.loadFileURL(indexURL, allowingReadAccessTo: webFolder)
            } else {
                showMissingFiles(in: webView)
            }
        } else {
            showMissingFiles(in: webView)
        }
        return webView
    }

    private func showMissingFiles(in webView: WKWebView) {
        let html = """
        <!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1"></head>
        <body style="font-family:-apple-system;padding:28px;color:#222">
        <h2>TKO HTML file not found</h2>
        <p>The build did not copy index.html into the app bundle.</p>
        <p>Please check the GitHub project resources and rebuild the IPA.</p>
        </body></html>
        """
        webView.loadHTMLString(html, baseURL: Bundle.main.bundleURL)
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("TKO WebView navigation failed: \(error.localizedDescription)")
        }
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("TKO WebView provisional navigation failed: \(error.localizedDescription)")
        }
    }
}
