//
//  PlaceMapCardView.swift
//  MemoryLand
//
//  Created by Louay Ziani on 10.12.2026.
//
//  small card that shows up after tapping a pin on the map.
//  the layout is in Map.storyboard, this class only styles it and fills it
//

import UIKit

class PlaceMapCardView: UIView {

    // MARK: - outlets

    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var countLabel: UILabel!
    @IBOutlet private weak var dateLabel: UILabel!
    @IBOutlet private weak var openButton: UIButton!

    // MARK: - data

    var onOpen: (() -> Void)?

    // MARK: - lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        setUpStyle()
    }

    // MARK: - showing data

    func configure(with place: Place) {
        photoImageView.image = PhotoStore.image(named: place.coverPhotoName)
        photoImageView.accessibilityLabel = "Photo of \(place.name)"
        nameLabel.text = place.name
        countLabel.text = "\(place.location) · \(place.memoriesText)"

        let icon = NSTextAttachment()
        icon.image = UIImage(systemName: "calendar")?.withTintColor(Theme.rust)
        icon.bounds = CGRect(x: 0, y: -2, width: 12, height: 12)
        let date = NSMutableAttributedString()
        date.append(NSAttributedString(attachment: icon))
        date.append(NSAttributedString(string: " " + place.visitDate.monthYearText))
        dateLabel.attributedText = date
    }

    // MARK: - styling

    private func setUpStyle() {
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.18
        layer.shadowRadius = 14
        layer.shadowOffset = CGSize(width: 0, height: 5)
        layer.borderWidth = 1
        layer.borderColor = UIColor.black.withAlphaComponent(0.06).cgColor

        photoImageView.layer.cornerRadius = 12
        photoImageView.backgroundColor = Theme.lavender

        nameLabel.font = Theme.card(16)
        nameLabel.textColor = UIColor(named: "MemoryBlue") ?? Theme.navy
        countLabel.font = Theme.text(12, weight: "Medium")
        countLabel.textColor = Theme.rust
        dateLabel.font = Theme.text(11)
        dateLabel.textColor = Theme.textGray

        var buttonConfig = UIButton.Configuration.filled()
        buttonConfig.title = "Open"
        buttonConfig.baseBackgroundColor = Theme.rust
        buttonConfig.baseForegroundColor = .white
        buttonConfig.cornerStyle = .capsule
        buttonConfig.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20)
        openButton.configuration = buttonConfig
    }

    // MARK: - actions

    @IBAction private func openTapped(_ sender: UIButton) {
        onOpen?()
    }
}
