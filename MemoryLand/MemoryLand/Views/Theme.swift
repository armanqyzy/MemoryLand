//
//  Theme.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

//import Foundation

import UIKit
import CoreText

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

    /// Sour Gummy is one variable font file. Its name gives the Black (heaviest) look,
    /// which we use for the "Memory Land" logo.
    static func logo(_ size: CGFloat) -> UIFont {
        UIFont(name: "SourGummy-Black", size: size) ?? .systemFont(ofSize: size, weight: .black)
    }

    /// Same font, but SemiBold (weight 600) for place names on cards.
    /// The weight of a variable font is set with its "wght" axis.
    static func card(_ size: CGFloat) -> UIFont {
        let weightAxis = 0x77676874 // the letters "wght" written as one number
        let variation = UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String)
        let descriptor = UIFontDescriptor(fontAttributes: [
            .name: "SourGummy-Black",
            variation: [weightAxis: 600]
        ])
        return UIFont(descriptor: descriptor, size: size)
    }
}
