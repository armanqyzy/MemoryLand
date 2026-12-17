//
//  FloatingTabBarController.swift
//  MemoryLand
//
//  Created by Anara Arman on 17.12.2026.
//

import UIKit

/// Tab bar as a white floating capsule above the bottom edge, like in Figma.
/// On iOS 26 and newer the system tab bar already floats, so there only the colors and font change.
class FloatingTabBarController: UITabBarController, UITabBarControllerDelegate {

    private let barHeight: CGFloat = 64
    private let sideInset: CGFloat = 36
    /// A normal tab bar item is 49 points high, so in a 64 point capsule it is moved down to the middle.
    private let itemShift: CGFloat = 7

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        styleTabBar()
    }

    /// Puts the tab bar in the middle above the bottom edge instead of along it.
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if #available(iOS 26.0, *) { return }

        let bottom = view.bounds.height - max(view.safeAreaInsets.bottom, 12)
        tabBar.frame = CGRect(
            x: sideInset,
            y: bottom - barHeight,
            width: view.bounds.width - sideInset * 2,
            height: barHeight
        )
    }

    // MARK: - Styling

    private func styleTabBar() {
        let appearance = UITabBarAppearance()
        if #available(iOS 26.0, *) {
            appearance.configureWithDefaultBackground()
        } else {
            // the white capsule below is the background, so the bar itself is clear
            appearance.configureWithTransparentBackground()
        }

        // Sour Gummy like the titles in Figma: grey tabs, the open one is rust
        let font = Theme.card(12)
        for layout in [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance] {
            layout.normal.iconColor = Theme.textGray
            layout.normal.titleTextAttributes = [.foregroundColor: Theme.textGray, .font: font]
            layout.selected.iconColor = Theme.rust
            layout.selected.titleTextAttributes = [.foregroundColor: Theme.rust, .font: font]
        }
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance

        if #available(iOS 26.0, *) { return }

        // white capsule with a thin dark border and a soft shadow
        tabBar.backgroundColor = .white
        tabBar.layer.cornerRadius = barHeight / 2
        tabBar.layer.borderWidth = 1
        tabBar.layer.borderColor = Theme.titleDark.withAlphaComponent(0.8).cgColor
        tabBar.layer.shadowColor = UIColor.black.cgColor
        tabBar.layer.shadowOpacity = 0.25
        tabBar.layer.shadowRadius = 12
        tabBar.layer.shadowOffset = CGSize(width: 0, height: 4)

        for controller in viewControllers ?? [] {
            controller.tabBarItem.imageInsets = UIEdgeInsets(top: itemShift, left: 0, bottom: -itemShift, right: 0)
            controller.tabBarItem.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: itemShift)
        }
    }

    // MARK: - UITabBarControllerDelegate

    /// The tapped tab jumps a little, with a light vibration.
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        Haptics.tap()

        // the item buttons inside the tab bar, from left to right
        let itemViews = tabBar.subviews
            .filter { $0 is UIControl }
            .sorted { $0.frame.minX < $1.frame.minX }
        guard selectedIndex < itemViews.count else { return }
        let itemView = itemViews[selectedIndex]

        UIView.animate(withDuration: 0.12, animations: {
            itemView.transform = CGAffineTransform(scaleX: 1.18, y: 1.18)
        }, completion: { _ in
            UIView.animate(withDuration: 0.35, delay: 0, usingSpringWithDamping: 0.45, initialSpringVelocity: 0.6) {
                itemView.transform = .identity
            }
        })
    }
}
