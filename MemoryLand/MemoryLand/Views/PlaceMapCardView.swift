//
//  PlaceMapCardView.swift
//  MemoryLand
//
//  Created by Louay Ziani on 10.12.2026.
//
//  A compact preview card displayed after selecting a numbered map pin.
//

import UIKit

final class PlaceMapCardView: UIView {

    var onOpen: (() -> Void)?

    private let photoImageView = UIImageView()
    private let nameLabel = UILabel()
    private let countLabel = UILabel()
    private let dateLabel = UILabel()
    private let openButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUpView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpView()
    }

    func configure(with place: Place) {
        photoImageView.image = PhotoStore.image(named: place.coverPhotoName)
        photoImageView.accessibilityLabel = "Photo of \(place.name)"
        nameLabel.text = place.name
        countLabel.text = "\(place.location) · \(place.memoriesText)"

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "LLLL yyyy"
        let icon = NSTextAttachment()
        icon.image = UIImage(systemName: "calendar")?.withTintColor(Theme.rust)
        icon.bounds = CGRect(x: 0, y: -2, width: 12, height: 12)
        let date = NSMutableAttributedString()
        date.append(NSAttributedString(attachment: icon))
        date.append(NSAttributedString(string: " " + formatter.string(from: place.visitDate)))
        dateLabel.attributedText = date
    }

    private func setUpView() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .white
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.18
        layer.shadowRadius = 14
        layer.shadowOffset = CGSize(width: 0, height: 5)
        layer.borderWidth = 1
        layer.borderColor = UIColor.black.withAlphaComponent(0.06).cgColor

        photoImageView.translatesAutoresizingMaskIntoConstraints = false
        photoImageView.contentMode = .scaleAspectFill
        photoImageView.clipsToBounds = true
        photoImageView.layer.cornerRadius = 12
        photoImageView.backgroundColor = Theme.lavender

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = Theme.card(16)
        nameLabel.textColor = UIColor(named: "MemoryBlue") ?? Theme.navy
        nameLabel.numberOfLines = 1
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.7

        countLabel.translatesAutoresizingMaskIntoConstraints = false
        countLabel.font = Theme.text(12, weight: "Medium")
        countLabel.textColor = Theme.rust
        countLabel.numberOfLines = 1

        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.font = Theme.text(11)
        dateLabel.textColor = Theme.textGray
        dateLabel.numberOfLines = 1

        var buttonConfig = UIButton.Configuration.filled()
        buttonConfig.title = "Open"
        buttonConfig.baseBackgroundColor = Theme.rust
        buttonConfig.baseForegroundColor = .white
        buttonConfig.cornerStyle = .capsule
        buttonConfig.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20)
        openButton.translatesAutoresizingMaskIntoConstraints = false
        openButton.configuration = buttonConfig
        openButton.titleLabel?.font = Theme.text(13, weight: "Bold")
        openButton.addTarget(self, action: #selector(openTapped), for: .touchUpInside)

        let detailsStack = UIStackView(arrangedSubviews: [nameLabel, countLabel, dateLabel])
        detailsStack.translatesAutoresizingMaskIntoConstraints = false
        detailsStack.axis = .vertical
        detailsStack.alignment = .leading
        detailsStack.spacing = 3

        addSubview(photoImageView)
        addSubview(detailsStack)
        addSubview(openButton)
        openButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 80),
            photoImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            photoImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            photoImageView.widthAnchor.constraint(equalToConstant: 56),
            photoImageView.heightAnchor.constraint(equalToConstant: 56),
            detailsStack.leadingAnchor.constraint(equalTo: photoImageView.trailingAnchor, constant: 10),
            detailsStack.trailingAnchor.constraint(equalTo: openButton.leadingAnchor, constant: -8),
            detailsStack.centerYAnchor.constraint(equalTo: centerYAnchor),
            openButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            openButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            openButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 32)
        ])
    }

    @objc private func openTapped() {
        onOpen?()
    }
}
