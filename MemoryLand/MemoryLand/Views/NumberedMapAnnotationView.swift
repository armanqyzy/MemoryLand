//
//  NumberedMapAnnotationView.swift
//  MemoryLand
//
//  Rust-colored numbered marker used by the Map screen.
//

import MapKit
import UIKit

final class NumberedMapAnnotationView: MKAnnotationView {
    static let reuseIdentifier = "NumberedMapAnnotationView"

    private let numberLabel = UILabel()
    private let markerDiameter: CGFloat = 38

    override var annotation: MKAnnotation? {
        didSet { updateNumber() }
    }

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        configureView()
        updateNumber()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureView()
        updateNumber()
    }

    private func configureView() {
        frame = CGRect(x: 0, y: 0, width: markerDiameter, height: markerDiameter)
        bounds = frame
        centerOffset = CGPoint(x: 0, y: -markerDiameter / 2)
        canShowCallout = true
        displayPriority = .required
        collisionMode = .circle

        backgroundColor = .clear
        image = nil

        layer.cornerRadius = markerDiameter / 2
        layer.backgroundColor = Theme.rust.cgColor
        layer.borderColor = UIColor.white.cgColor
        layer.borderWidth = 2.5
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.2
        layer.shadowRadius = 3
        layer.shadowOffset = CGSize(width: 0, height: 2)

        numberLabel.translatesAutoresizingMaskIntoConstraints = false
        numberLabel.textAlignment = .center
        numberLabel.textColor = .white
        numberLabel.font = Theme.text(15, weight: "Bold")
        numberLabel.adjustsFontSizeToFitWidth = true
        numberLabel.minimumScaleFactor = 0.7
        addSubview(numberLabel)

        NSLayoutConstraint.activate([
            numberLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            numberLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            numberLabel.topAnchor.constraint(equalTo: topAnchor),
            numberLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func updateNumber() {
        guard let placeAnnotation = annotation as? PlaceMapAnnotation else {
            numberLabel.text = nil
            return
        }
        numberLabel.text = "\(placeAnnotation.number)"
        accessibilityLabel = "\(placeAnnotation.number), \(placeAnnotation.placeName)"
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        numberLabel.text = nil
        accessibilityLabel = nil
        annotation = nil
    }
}
