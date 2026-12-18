//
//  NavigationButtons.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import UIKit

// buttons for the navigation bar that look like the Figma design.
// a UIButton with a configuration is put inside a UIBarButtonItem
enum NavigationButtons {

    // "‹ Map": white chevron and title with a soft shadow, so it is readable on the flag
    static func back(title: String, target: Any?, action: Selector) -> UIBarButtonItem {
        var config = UIButton.Configuration.plain()
        config.title = title
        config.image = UIImage(systemName: "chevron.left")
        config.imagePadding = 6
        config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 8)
        config.titleTextAttributesTransformer = font(Theme.text(16, weight: "Medium"))

        let button = UIButton(configuration: config)
        button.addTarget(target, action: action, for: .touchUpInside)
        button.accessibilityLabel = "Back to \(title)"
        Theme.addSoftShadow(to: button)
        return UIBarButtonItem(customView: button)
    }

    // white "Filter" pill on the right
    static func filterPill(target: Any?, action: Selector) -> UIBarButtonItem {
        var config = UIButton.Configuration.filled()
        config.title = "Filter"
        config.baseBackgroundColor = .white
        config.baseForegroundColor = Theme.titleDark
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16)
        config.titleTextAttributesTransformer = font(Theme.text(14, weight: "Medium"))

        let button = UIButton(configuration: config)
        button.addTarget(target, action: action, for: .touchUpInside)
        return UIBarButtonItem(customView: button)
    }

    // keeps the button's title in our font
    private static func font(_ font: UIFont) -> UIConfigurationTextAttributesTransformer {
        UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = font
            return outgoing
        }
    }
}
