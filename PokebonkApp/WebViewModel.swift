import Foundation
import WebKit

/// 负责加载状态、错误提示和重新加载。
/// WKWebView 的回调都在主线程，这里不加 actor 注解，
/// 配合 SWIFT_VERSION=5.0 避免 Swift 6 严格并发下的隔离报错。
final class WebViewModel: ObservableObject {
    @Published var isLoading = true
    @Published var errorMessage: String?

    weak var webView: WKWebView?

    func load(_ url: URL, in target: WKWebView? = nil) {
        guard let webView = target ?? self.webView else { return }
        isLoading = true
        errorMessage = nil
        webView.load(URLRequest(url: url))
    }
}
