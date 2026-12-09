//
//  Theme.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

//import Foundation

import UIKit

enum Theme {
    
//colors
    static let navy = UIColor(named: "Navy") ?? .systemBlue
    static let rust = UIColor(named: "Rust") ?? .systemOrange
    static let textGray = UIColor(named: "TextGray") ?? .gray
    static let titleDark = UIColor(named: "TitleDark") ?? .black
    static let favoritesRed = UIColor(named: "FavoritesRed") ?? .systemRed
    static let lavender = UIColor(named: "Lavender") ?? .systemGray5
    static let fieldBorder = UIColor(red: 0.91, green: 0.84, blue: 0.84, alpha: 1)

//fonts
    static func text(_ size: CGFloat, weight: String = "Regular") -> UIFont {
        UIFont(name: "Montserrat-\(weight)", size: size) ?? .systemFont(ofSize: size)
    }

    static func title(_ size: CGFloat) -> UIFont {
        UIFont(name: "SpecialGothicExpandedOne-Regular", size: size) ?? .boldSystemFont(ofSize: size)
    }

    static func card(_ size: CGFloat) -> UIFont {
        UIFont(name: "SourGummy-Black_SemiBold", size: size) ?? .systemFont(ofSize: size, weight: .semibold)
    }
}
