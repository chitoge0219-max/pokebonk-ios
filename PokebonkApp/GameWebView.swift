import SwiftUI
import WebKit
import UIKit

/// 站点是 WebGL 3D 游戏，manifest 声明 display: fullscreen / orientation: landscape。
/// 这里用 WKWebView 全屏承载，并关闭一切会干扰触控的浏览器行为。
struct GameWebView: UIViewRepresentable {
    let url: URL
    @ObservedObject var model: WebViewModel

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()

        // 游戏需要音频自动播放（比如音效、开场音乐），默认 WKWebView 会拦截。
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        // 让 WebGL / Canvas 拿到最高可用性能，站点本身会按设备能力降画质。
        if #available(iOS 16.4, *) {
            configuration.preferences.isElementFullscreenEnabled = true
        }
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false

        // 站点靠 localStorage 存会话、设置、游客存档，必须用持久化 store，否则每次启动都丢。
        configuration.websiteDataStore = .default()

        // 禁用长按选择/放大镜等系统手势，避免在战斗时误触弹出菜单。
        let script = WKUserScript(
            source: """
            (function () {
              var style = document.createElement('style');
              style.textContent = `
                html, body {
                  overscroll-behavior: none;
                  -webkit-user-select: none;
                  -webkit-touch-callout: none;
                  -webkit-tap-highlight-color: transparent;
                }
              `;
              (document.head || document.documentElement).appendChild(style);
            })();
            """,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        configuration.userContentController.addUserScript(script)

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsLinkPreview = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.showsVerticalScrollIndicator = false

        // 与站点 background_color / theme_color 一致，避免加载时闪白。
        let background = UIColor(red: 0x1a / 255.0, green: 0x16 / 255.0, blue: 0x30 / 255.0, alpha: 1)
        webView.isOpaque = true
        webView.backgroundColor = background
        webView.scrollView.backgroundColor = background

        if #available(iOS 16.4, *) {
            webView.isInspectable = true
        }

        model.webView = webView
        model.load(url, in: webView)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private let model: WebViewModel
        private let allowedHosts = ["pokebonk.com", "www.pokebonk.com"]

        init(model: WebViewModel) {
            self.model = model
            super.init()
        }

        // 站内链接留在 WebView，外部链接（如 Discord）交给系统浏览器。
        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            let scheme = url.scheme?.lowercased() ?? ""
            let host = url.host?.lowercased() ?? ""

            if scheme == "http" || scheme == "https" {
                if allowedHosts.contains(host) || host.hasSuffix(".pokebonk.com") {
                    decisionHandler(.allow)
                } else {
                    decisionHandler(.cancel)
                    openExternally(url)
                }
                return
            }

            // 自定义 scheme（mailto: 等）交给系统处理。
            decisionHandler(.cancel)
            openExternally(url)
        }

        private func openExternally(_ url: URL) {
            DispatchQueue.main.async {
                if UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url)
                }
            }
        }

        // 站点若用 window.open / target=_blank 打开同域页面，直接在当前 WebView 内加载。
        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if navigationAction.targetFrame == nil,
               let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            model.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            model.isLoading = false
            model.errorMessage = nil
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            model.isLoading = false
            model.errorMessage = error.localizedDescription
        }

        func webView(
            _ webView: WKWebView,
            didFail navigation: WKNavigation!,
            withError error: Error
        ) {
            model.isLoading = false
            model.errorMessage = error.localizedDescription
        }
    }
}
