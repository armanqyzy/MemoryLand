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

    /// Sour Gummy is one variable font file. Its look is chosen with two settings ("axes"):
    /// weight (wght, 100...900) and width (wdth, 100...125).
    /// The logo is the heaviest and widest version, like in Figma.
    static func logo(_ size: CGFloat) -> UIFont {
        sourGummy(size, weight: 900, width: 125)
    }

    /// SemiBold, normal width, for place names on cards.
    static func card(_ size: CGFloat) -> UIFont {
        sourGummy(size, weight: 600, width: 100)
    }

    private static func sourGummy(_ size: CGFloat, weight: Int, width: Int) -> UIFont {
        let weightAxis = 0x77676874 // the letters "wght" written as one number
        let widthAxis = 0x77647468  // the letters "wdth" written as one number
        let variation = UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String)
        let descriptor = UIFontDescriptor(fontAttributes: [
            .name: "SourGummy-Black",
            variation: [weightAxis: weight, widthAxis: width]
        ])
        return UIFont(descriptor: descriptor, size: size)
    }
}
