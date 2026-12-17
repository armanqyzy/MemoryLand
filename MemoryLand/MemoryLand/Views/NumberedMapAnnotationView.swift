//
//  NumberedMapAnnotationView.swift
//  MemoryLand
//
//  Created by Louay Ziani on 09.12.2026.
//

import MapKit
import UIKit

/// Our own pin: a rust circle with a white border and the place number inside.
class NumberedMapAnnotationView: MKAnnotationView {

    static let reuseIdentifier = "NumberedPin"

    private let numberLabel = UILabel()
    private let size: CGFloat = 38

    /// MapKit gives a reused pin a new annotation, so we update the number every time.
    override var annotation: MKAnnotation? {
        didSet {
            showNumber()
        }
    }

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        setUpStyle()
        showNumber()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpStyle()
    }

    private func setUpStyle() {
        frame = CGRect(x: 0, y: 0, width: size, height: size)
        // move the circle up so it stands on the place, not covers it
        centerOffset = CGPoint(x: 0, y: -size / 2)
        // the white card at the bottom shows the place, so no MapKit bubble
        canShowCallout = false
        // without this MapKit hides pins that overlap (New York and Niagara Falls)
        displayPriority = .required

        layer.cornerRadius = size / 2
        layer.backgroundColor = Theme.rust.cgColor
        layer.borderColor = UIColor.white.cgColor
        layer.borderWidth = 2.5
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.2
        layer.shadowRadius = 3
        layer.shadowOffset = CGSize(width: 0, height: 2)

        numberLabel.frame = CGRect(x: 0, y: 0, width: size, height: size)
        numberLabel.textAlignment = .center
        numberLabel.textColor = .white
        numberLabel.font = Theme.text(15, weight: "Bold")
        addSubview(numberLabel)
    }

    /// The selected pin grows and gets a rust glow around it, like in Figma.
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        UIView.animate(withDuration: animated ? 0.2 : 0) {
            self.transform = selected ? CGAffineTransform(scaleX: 1.3, y: 1.3) : .identity
        }
        layer.shadowColor = selected ? Theme.rust.cgColor : UIColor.black.cgColor
        layer.shadowOpacity = selected ? 0.7 : 0.2
        layer.shadowRadius = selected ? 12 : 3
        layer.shadowOffset = selected ? .zero : CGSize(width: 0, height: 2)
        zPriority = selected ? .max : .defaultUnselected
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        transform = .identity
    }

    private func showNumber() {
        guard let pin = annotation as? PlaceMapAnnotation else {
            numberLabel.text = nil
            return
        }
        numberLabel.text = "\(pin.number)"
    }
}
