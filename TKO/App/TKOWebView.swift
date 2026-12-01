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

        // Search both the expected resource folder and the app bundle root.
        let bundle = Bundle.main
        let candidates: [URL?] = [
            bundle.url(forResource: "index", withExtension: "html", subdirectory: "WebApp"),
            bundle.resourceURL?.appendingPathComponent("WebApp", isDirectory: true)
                .appendingPathComponent("index.html"),
            bundle.url(forResource: "index", withExtension: "html")
        ]

        if let indexURL = candidates.compactMap({ $0 }).first(where: {
            FileManager.default.fileExists(atPath: $0.path)
        }) {
            let readAccessURL = indexURL.deletingLastPathComponent()
            webView.loadFileURL(indexURL, allowingReadAccessTo: readAccessURL)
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
        <p>index.html is missing from the installed app resources.</p>
        <p>Please rebuild using the latest GitHub Actions workflow.</p>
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
