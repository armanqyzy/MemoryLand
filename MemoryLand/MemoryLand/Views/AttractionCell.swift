//
//  AttractionCell.swift
//  MemoryLand
//
//  Created by Louay Ziani on 07.12.2026.
//

import UIKit
import Kingfisher

class AttractionCell: UITableViewCell {

    static let reuseIdentifier = "AttractionCell"

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var thumbnailImageView: UIImageView!
    @IBOutlet private weak var textStackView: UIStackView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!

    @IBOutlet private weak var skeletonView: UIView!
    @IBOutlet private weak var skeletonBarOne: UIView!
    @IBOutlet private weak var skeletonBarTwo: UIView!
    @IBOutlet private weak var skeletonBarThree: UIView!

    /// The URL this reusable cell currently represents. Prevents an old image
    /// completion from updating a cell after it has been scrolled onto another row.
    private var representedImageURL: URL?

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()

        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.layer.cornerRadius = 20
        thumbnailImageView.layer.cornerRadius = 14
        thumbnailImageView.clipsToBounds = true

        nameLabel.font = Theme.text(17, weight: "Bold")
        nameLabel.textColor = Theme.titleDark
        nameLabel.numberOfLines = 1
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.7

        descriptionLabel.font = Theme.text(12)
        descriptionLabel.textColor = Theme.textGray
        descriptionLabel.numberOfLines = 3

        for bar in [skeletonBarOne, skeletonBarTwo, skeletonBarThree] {
            bar?.layer.cornerRadius = 6
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        thumbnailImageView.kf.cancelDownloadTask()
        representedImageURL = nil
        thumbnailImageView.image = nil
        thumbnailImageView.backgroundColor = Theme.lavender
        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.tintColor = nil
        nameLabel.text = nil
        descriptionLabel.text = nil
        textStackView.isHidden = false
        skeletonView.isHidden = true
    }

    // MARK: - Configure

    func configure(with info: PlaceInfo) {
        showContent(true)

        nameLabel.text = info.title
        descriptionLabel.text = info.extract

        thumbnailImageView.kf.cancelDownloadTask()
        thumbnailImageView.tintColor = nil
        thumbnailImageView.image = nil
        guard let url = info.imageURL else {
            representedImageURL = nil
            showPhotoPlaceholder()
            return
        }

        representedImageURL = url
        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.kf.setImage(with: url, options: [.transition(.fade(0.2))]) { [weak self] result in
            guard let self = self, self.representedImageURL == url else { return }
            if case .failure(let error) = result, !error.isTaskCancelled {
                self.showPhotoPlaceholder()
            }
        }
    }

    /// Placeholder bars while Wikipedia is loading (same look as the loading screen in Figma).
    func showSkeleton() {
        thumbnailImageView.kf.cancelDownloadTask()
        representedImageURL = nil
        nameLabel.text = nil
        descriptionLabel.text = nil
        showContent(false)
    }

    // MARK: - Helpers

    private func showContent(_ isContent: Bool) {
        textStackView.isHidden = !isContent
        skeletonView.isHidden = isContent

        if isContent {
            cardView.backgroundColor = .white
            thumbnailImageView.backgroundColor = Theme.lavender
        } else {
            let barColor = UIColor(named: "SkeletonBar") ?? .systemRed
            cardView.backgroundColor = UIColor(named: "SkeletonCard") ?? .systemGray5
            thumbnailImageView.backgroundColor = UIColor(named: "SkeletonImage") ?? .systemGray4
            thumbnailImageView.image = nil
            skeletonBarOne.backgroundColor = barColor
            skeletonBarTwo.backgroundColor = .white
            skeletonBarThree.backgroundColor = barColor
        }
    }

    private func showPhotoPlaceholder() {
        thumbnailImageView.image = UIImage(systemName: "photo")
        thumbnailImageView.contentMode = .center
        thumbnailImageView.tintColor = Theme.navy
    }
}
