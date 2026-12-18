//
//  Theme+Styles.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import UIKit

// small style helpers used on more than one screen, so each rule lives in one place
extension Theme {

    // white rounded box with a thin border, like the fields in Figma
    static func styleField(_ field: UIView) {
        field.backgroundColor = .white
        field.layer.cornerRadius = 12
        field.layer.borderWidth = 1
        field.layer.borderColor = fieldBorder.cgColor
    }

    // space on the left so the text doesn't stick to the border
    static func addPadding(to textField: UITextField, width: CGFloat = 16) {
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: width, height: 44))
        textField.leftViewMode = .always
    }

    // small dark shadow, so white text or buttons can be seen on the white parts of the flag
    static func addSoftShadow(to view: UIView, opacity: Float = 0.45) {
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = opacity
        view.layer.shadowRadius = 3
        view.layer.shadowOffset = CGSize(width: 0, height: 1)
    }

    // see-through navigation bar with white text, for screens that draw the flag behind it
    static func makeTransparent(_ item: UINavigationItem) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        item.standardAppearance = appearance
        item.scrollEdgeAppearance = appearance
        item.compactAppearance = appearance
    }

    // filled or empty heart, the same on every screen that has one
    static func showHeart(on button: UIButton, isFavorite: Bool) {
        guard var config = button.configuration else { return }
        config.image = UIImage(systemName: isFavorite ? "heart.fill" : "heart")
        button.configuration = config
        button.accessibilityLabel = isFavorite ? "Remove from favorites" : "Add to favorites"
    }

    // the "+" tile in Figma has a dashed border. layer.borderWidth can't be dashed, so we draw it
    static func addDashedBorder(to view: UIView, size: CGFloat = 72) {
        let border = CAShapeLayer()
        let frame = CGRect(x: 0.5, y: 0.5, width: size - 1, height: size - 1)
        border.path = UIBezierPath(roundedRect: frame, cornerRadius: 12).cgPath
        border.strokeColor = textGray.withAlphaComponent(0.5).cgColor
        border.fillColor = UIColor.clear.cgColor
        border.lineWidth = 1
        border.lineDashPattern = [4, 4]
        view.layer.addSublayer(border)
    }

    // "Memory Land" in white letters with a hard black shadow
    static func logoText(_ text: String, size: CGFloat) -> NSAttributedString {
        NSAttributedString(string: text, attributes: [.font: logo(size), .foregroundColor: UIColor.white])
    }

    // the same text in black and a bit fatter. a second label shows it behind the white one,
    // so it looks like an outline (a real outline on this font draws lines inside the letters)
    static func logoOutlineText(_ text: String, size: CGFloat) -> NSAttributedString {
        let shadow = NSShadow()
        shadow.shadowColor = UIColor.black
        shadow.shadowOffset = CGSize(width: 2, height: 3)
        return NSAttributedString(string: text, attributes: [
            .font: logo(size),
            .foregroundColor: UIColor.black,
            .strokeColor: UIColor.black,
            .strokeWidth: -14,
            .shadow: shadow
        ])
    }
}
