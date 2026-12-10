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
        countLabel.text = place.memoriesText

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        dateLabel.text = formatter.string(from: place.visitDate)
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
        nameLabel.font = Theme.text(16, weight: "Bold")
        nameLabel.textColor = Theme.titleDark
        nameLabel.numberOfLines = 2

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

        let detailsStack = UIStackView(arrangedSubviews: [nameLabel, countLabel, dateLabel, UIView(), openButton])
        detailsStack.translatesAutoresizingMaskIntoConstraints = false
        detailsStack.axis = .vertical
        detailsStack.alignment = .leading
        detailsStack.spacing = 5

        addSubview(photoImageView)
        addSubview(detailsStack)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 142),
            photoImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            photoImageView.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            photoImageView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            photoImageView.widthAnchor.constraint(equalToConstant: 116),
            detailsStack.leadingAnchor.constraint(equalTo: photoImageView.trailingAnchor, constant: 14),
            detailsStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            detailsStack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            detailsStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            openButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 32)
        ])
    }

    @objc private func openTapped() {
        onOpen?()
    }
}
