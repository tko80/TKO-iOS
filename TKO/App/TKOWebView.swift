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

        // The GitHub workflow copies TKO/WebApp into the app bundle as WebApp/.
        let webFolder = Bundle.main.bundleURL.appendingPathComponent("WebApp", isDirectory: true)
        let folderIndex = webFolder.appendingPathComponent("index.html")
        let rootIndex = Bundle.main.bundleURL.appendingPathComponent("index.html")

        if FileManager.default.fileExists(atPath: folderIndex.path) {
            webView.loadFileURL(folderIndex, allowingReadAccessTo: webFolder)
        } else if FileManager.default.fileExists(atPath: rootIndex.path) {
            webView.loadFileURL(rootIndex, allowingReadAccessTo: Bundle.main.bundleURL)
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
