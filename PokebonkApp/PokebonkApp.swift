import SwiftUI
import UIKit

@main
struct PokebonkApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

/// 站点 manifest 声明 orientation: landscape、display: fullscreen，
/// 所以这里把 App 锁成横屏（Info.plist 里也做了同样的事，两处保险）。
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        .landscape
    }
}
