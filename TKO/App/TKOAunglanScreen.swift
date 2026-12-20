import SwiftUI
import WebKit
import UIKit
import UserNotifications

/// Aunglan runs inside TKO using the same hosted Aunglan website as the standalone app.
struct TKOAunglanScreen: View {
    let onClose: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TKOAunglanWebView()
                .ignoresSafeArea()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.black.opacity(0.62))
                    .clipShape(Circle())
            }
            .padding(.top, 52)
            .padding(.trailing, 14)
            .accessibilityLabel("Close Aunglan")
        }
        .background(Color.black)
    }
}

private struct TKOAunglanWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(context.coordinator, name: "aunglanPWA")
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator

        if let file = Bundle.main.url(forResource: "aunglan-v9", withExtension: "html", subdirectory: "WebApp"),
           let html = try? String(contentsOf: file, encoding: .utf8) {
            webView.loadHTMLString(html, baseURL: URL(string: "https://tko80.github.io/Aunglan-iPhone/"))
        }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let webView = message.webView else { return }
            let center = UNUserNotificationCenter.current()
            if let command = message.body as? String {
                if command == "syncNotiState" {
                    center.getNotificationSettings { settings in
                        let enabled = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
                        DispatchQueue.main.async {
                            let js = enabled
                                ? "localStorage.setItem('aunglan_noti_enabled','1'); if(document.getElementById('notify')) document.getElementById('notify').textContent='✅ iPhone Notifications Enabled';"
                                : "localStorage.removeItem('aunglan_noti_enabled'); if(document.getElementById('notify')) document.getElementById('notify').textContent='🔔 Enable iPhone Notifications';"
                            webView.evaluateJavaScript(js, completionHandler: nil)
                        }
                    }
                } else if command == "showHelp" || command == "requestNoti" {
                    center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                        DispatchQueue.main.async {
                            if granted {
                                webView.evaluateJavaScript("localStorage.setItem('aunglan_noti_enabled','1'); if(document.getElementById('notify')) document.getElementById('notify').textContent='✅ iPhone Notifications Enabled'; alert('✅ iPhone Notifications ဖွင့်ပြီးပါပြီ');", completionHandler: nil)
                            } else if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                }
            } else if let data = message.body as? [String: Any], data["type"] as? String == "newUpdate" {
                guard UIApplication.shared.applicationState != .active else { return }
                let content = UNMutableNotificationContent()
                content.title = (data["announcement"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Aunglan"
                content.body = "📌 Next — " + (data["location"] as? String ?? "")
                content.sound = .default
                center.add(UNNotificationRequest(identifier: "aunglan.latest.update", content: content, trigger: nil), withCompletionHandler: nil)
            }
        }

        private func openExternally(_ url: URL) {
            DispatchQueue.main.async {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }

        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.cancel)
                return
            }

            let scheme = (url.scheme ?? "").lowercased()
            let host = (url.host ?? "").lowercased()

            if ["tel", "sms", "mailto", "kbzpay", "viber"].contains(scheme) {
                decisionHandler(.cancel)
                openExternally(url)
                return
            }
            if scheme == "https" && host == "apps.apple.com" {
                decisionHandler(.cancel)
                openExternally(url)
                return
            }
            if scheme == "http" || scheme == "https" {
                decisionHandler(.allow)
                return
            }

            decisionHandler(.cancel)
            openExternally(url)
        }

        func webView(_ webView: WKWebView,
                     runJavaScriptAlertPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo,
                     completionHandler: @escaping () -> Void) {
            let alert = UIAlertController(title: "Aunglan", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
            present(alert, from: webView)
        }

        func webView(_ webView: WKWebView,
                     runJavaScriptConfirmPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo,
                     completionHandler: @escaping (Bool) -> Void) {
            let alert = UIAlertController(title: "Aunglan", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
            alert.addAction(UIAlertAction(title: "Continue", style: .default) { _ in completionHandler(true) })
            present(alert, from: webView)
        }

        private func present(_ alert: UIAlertController, from webView: WKWebView) {
            guard let controller = webView.window?.rootViewController else { return }
            var top = controller
            while let presented = top.presentedViewController { top = presented }
            top.present(alert, animated: true)
        }
    }
}
