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

        // Resolve the bundled WebApp folder directly. This avoids relying on
        // a guessed resourceURL path and grants access to local CSS/JS/images.
        if let indexURL = Bundle.main.url(
            forResource: "index",
            withExtension: "html",
            subdirectory: "WebApp"
        ) {
            let webAppFolder = indexURL.deletingLastPathComponent()
            webView.loadFileURL(indexURL, allowingReadAccessTo: webAppFolder)
        } else if let indexURL = Bundle.main.url(forResource: "index", withExtension: "html") {
            // Fallback for builds that flatten the WebApp resource folder.
            webView.loadFileURL(indexURL, allowingReadAccessTo: Bundle.main.bundleURL)
        } else {
            let message = """
            <html><body style='font-family:-apple-system;padding:28px;color:#222'>
            <h2>TKO files not found</h2>
            <p>The app could not find WebApp/index.html inside the installed app.</p>
            <p>Please check that the WebApp folder is included in the Xcode project resources.</p>
            </body></html>
            """
            webView.loadHTMLString(message, baseURL: Bundle.main.bundleURL)
        }
        return webView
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
