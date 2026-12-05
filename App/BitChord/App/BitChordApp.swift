import SwiftUI
import UIKit

// Ports MainActivity.kt's entry point and BitChordApplication.kt's process start.

@main
struct BitChordApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

/// UIKit callbacks SwiftUI has no modifier for.
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UITableView.appearance().backgroundColor = UIColor(AppTheme.background)
        UICollectionView.appearance().backgroundColor = UIColor(AppTheme.background)
        UIScrollView.appearance().backgroundColor = UIColor(AppTheme.background)
        UINavigationBar.appearance().tintColor = UIColor(AppTheme.accent)
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(AppTheme.background)
        tabBarAppearance.selectionIndicatorTintColor = UIColor(AppTheme.creamElevated)
        tabBarAppearance.stackedLayoutAppearance.normal.iconColor = UIColor(AppTheme.textSecondary)
        tabBarAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(AppTheme.textSecondary)
        ]
        tabBarAppearance.stackedLayoutAppearance.selected.iconColor = UIColor(AppTheme.lyricsAccent)
        tabBarAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(AppTheme.lyricsAccent)
        ]
        UITabBar.appearance().tintColor = UIColor(AppTheme.lyricsAccent)
        UITabBar.appearance().unselectedItemTintColor = UIColor(AppTheme.textSecondary)
        UITabBar.appearance().standardAppearance = tabBarAppearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        }
        return true
    }

    /// Finished background downloads wake the app here; the download queue takes them over. A wake
    /// that launched the process has no window and so no model yet, which ``SystemAppAccess`` builds.
    func application(
        _ application: UIApplication,
        handleEventsForBackgroundURLSession identifier: String,
        completionHandler: @escaping () -> Void
    ) {
        MainActor.assumeIsolated {
            guard let model = SystemAppAccess.model() else {
                completionHandler()
                return
            }
            let done = UncheckedSendableBox(completionHandler)
            model.downloads.handleBackgroundEvents(identifier: identifier) { done.value() }
        }
    }
}

/// Carries a non-Sendable closure UIKit hands over across an isolation boundary it doesn't cross.
struct UncheckedSendableBox<Value>: @unchecked Sendable {
    let value: Value
    init(_ value: Value) { self.value = value }
}
