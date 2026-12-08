//
//  PlaceCell.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import UIKit

class PlaceCell: UITableViewCell {

    static let reuseIdentifier = "PlaceCell"

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var thumbnailImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var memoriesPillView: UIView!
    @IBOutlet private weak var memoriesLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!

    /// Called when the heart is tapped. The list controller flips the favorite.
    var onFavoriteTapped: (() -> Void)?

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "LLLL yyyy"
        return formatter
    }()

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()

        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.layer.cornerRadius = 20
        thumbnailImageView.layer.cornerRadius = 14
        thumbnailImageView.clipsToBounds = true
        memoriesPillView.layer.cornerRadius = 11

        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.7

        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .regular)
        let outline = UIImage(systemName: "heart", withConfiguration: symbolConfig)?
            .withTintColor(Theme.textGray, renderingMode: .alwaysOriginal)
        let filled = UIImage(systemName: "heart.fill", withConfiguration: symbolConfig)?
            .withTintColor(Theme.rust, renderingMode: .alwaysOriginal)
        favoriteButton.setImage(outline, for: .normal)
        favoriteButton.setImage(outline, for: .highlighted)
        favoriteButton.setImage(filled, for: .selected)
        favoriteButton.setImage(filled, for: [.selected, .highlighted])
        // A system button paints a tinted square behind the selected state; clear tint hides it.
        favoriteButton.tintColor = .clear
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onFavoriteTapped = nil
    }

    // MARK: - Configure

    func configure(with place: Place) {
        applyNormalStyle()

        nameLabel.text = place.name
        subtitleLabel.text = "\(place.location) · \(PlaceCell.dateFormatter.string(from: place.visitDate))"
        memoriesLabel.text = place.memoriesText
        favoriteButton.isSelected = FavoritesStore.shared.isFavorite(place)
        
        if let photo = UIImage(named: place.coverPhotoName) {
            thumbnailImageView.image = photo
            thumbnailImageView.contentMode = .scaleAspectFill
        } else {
            // No photo in the asset catalog yet, so show a neutral placeholder.
            thumbnailImageView.image = UIImage(systemName: "photo")
            thumbnailImageView.contentMode = .center
            thumbnailImageView.tintColor = Theme.navy
        }
    }

    /// Grey-red bars like the loading screen in Figma.
    func showSkeleton() {
        onFavoriteTapped = nil

        let barColor = UIColor(named: "SkeletonBar") ?? .systemRed

        cardView.backgroundColor = UIColor(named: "SkeletonCard") ?? .systemGray5
        thumbnailImageView.image = nil
        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.backgroundColor = UIColor(named: "SkeletonImage") ?? .systemGray4
        favoriteButton.isHidden = true

        styleAsBar(nameLabel, text: "Place name placeholder", color: barColor)
        styleAsBar(subtitleLabel, text: "State placeholder", color: .white)
        memoriesLabel.text = "3 memories"
        memoriesLabel.font = Theme.text(10)
        memoriesLabel.textColor = .clear
        memoriesPillView.backgroundColor = barColor
    }

    // MARK: - Styling

    private func applyNormalStyle() {
        cardView.backgroundColor = .white
        thumbnailImageView.backgroundColor = Theme.lavender
        favoriteButton.isHidden = false

        nameLabel.font = Theme.text(18, weight: "Bold")
        nameLabel.textColor = Theme.titleDark
        nameLabel.backgroundColor = .clear
        nameLabel.layer.cornerRadius = 0
        nameLabel.layer.masksToBounds = false

        subtitleLabel.font = Theme.text(13)
        subtitleLabel.textColor = Theme.textGray
        subtitleLabel.backgroundColor = .clear
        subtitleLabel.layer.cornerRadius = 0
        subtitleLabel.layer.masksToBounds = false

        memoriesLabel.font = Theme.text(12, weight: "Medium")
        memoriesLabel.textColor = UIColor(named: "TagText") ?? Theme.rust
        memoriesLabel.backgroundColor = .clear
        memoriesPillView.backgroundColor = UIColor(named: "TagBackground") ?? Theme.lavender
    }

    private func styleAsBar(_ label: UILabel, text: String, color: UIColor) {
        label.text = text
        label.font = Theme.text(10)
        label.textColor = .clear
        label.backgroundColor = color
        label.layer.cornerRadius = 6
        label.layer.masksToBounds = true
    }

    // MARK: - Actions

    @IBAction private func favoriteTapped() {
        onFavoriteTapped?()
    }
}
