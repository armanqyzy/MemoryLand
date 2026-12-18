//
//  AppDelegate.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        setUpTabBarStyle()
        return true
    }

    // the standard tab bar from Main.storyboard: rust for the open tab, grey for the others.
    // on iOS 26 and newer the system draws it as a floating glass capsule by itself
    private func setUpTabBarStyle() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        let font = Theme.card(12)
        for layout in [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance] {
            layout.normal.iconColor = Theme.textGray
            layout.normal.titleTextAttributes = [.foregroundColor: Theme.textGray, .font: font]
            layout.selected.iconColor = Theme.rust
            layout.selected.titleTextAttributes = [.foregroundColor: Theme.rust, .font: font]
        }
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    // MARK: - UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
    }

}

