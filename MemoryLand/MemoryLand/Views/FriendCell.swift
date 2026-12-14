//
//  FriendCell.swift
//  MemoryLand
//
//  Created by Anara Arman on 11.12.2026.
//

import UIKit

class FriendCell: UITableViewCell {

    static let reuseIdentifier = "FriendCell"

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var avatarLabel: UILabel!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var tagLabel: UILabel!
    @IBOutlet private weak var firstPhotoImageView: UIImageView!
    @IBOutlet private weak var secondPhotoImageView: UIImageView!
    @IBOutlet private weak var thirdPhotoImageView: UIImageView!
    @IBOutlet private weak var statsLabel: UILabel!

// lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()

        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 20

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = Theme.textGray
        chevron.setContentHuggingPriority(.required, for: .horizontal)
        (nameLabel.superview?.superview as? UIStackView)?.addArrangedSubview(chevron)
        statsLabel.adjustsFontSizeToFitWidth = true
        statsLabel.minimumScaleFactor = 0.7

        // circle with the first letter of name
        avatarLabel.backgroundColor = Theme.rust
        avatarLabel.textColor = .white
        avatarLabel.font = Theme.title(20)
        avatarLabel.textAlignment = .center
        avatarLabel.layer.cornerRadius = 24
        avatarLabel.layer.masksToBounds = true

        nameLabel.font = Theme.text(18, weight: "Bold")
        nameLabel.textColor = Theme.titleDark

        tagLabel.font = Theme.text(12, weight: "Medium")
        tagLabel.textColor = UIColor(named: "TagText") ?? Theme.rust

        statsLabel.font = Theme.text(13)
        statsLabel.textColor = Theme.textGray

        for imageView in [firstPhotoImageView, secondPhotoImageView, thirdPhotoImageView] {
            imageView?.layer.cornerRadius = 12
            imageView?.clipsToBounds = true
            imageView?.backgroundColor = Theme.lavender
        }
    }

//configure

    func configure(with friend: Friend) {
        avatarLabel.text = String(friend.name.prefix(1))
        nameLabel.text = friend.name
        tagLabel.text = friend.tagline

        // count all memories of all places
        var memoryCount = 0
        for place in friend.places {
            memoryCount += place.memories.count
        }
        let placesText = friend.places.count == 1 ? "1 place" : "\(friend.places.count) places"
        let memoriesText = memoryCount == 1 ? "1 memory" : "\(memoryCount) memories"
        if friend.name == "Louay" {
            statsLabel.text = "Arkansas · \(memoriesText) · lived in the US for a school year"
        } else if let lastTrip = friend.places.map({ $0.visitDate }).max() {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US")
            formatter.dateFormat = "LLLL yyyy"
            statsLabel.text = "\(placesText) · \(memoriesText) · last trip \(formatter.string(from: lastTrip))"
        } else {
            statsLabel.text = "\(placesText) · \(memoriesText)"
        }

        // covers first three places
        let imageViews = [firstPhotoImageView, secondPhotoImageView, thirdPhotoImageView]
        for index in 0..<imageViews.count {
            if index < friend.places.count,
               let photo = UIImage(named: friend.places[index].coverPhotoName) {
                imageViews[index]?.image = photo
                imageViews[index]?.contentMode = .scaleAspectFill
            } else {
                imageViews[index]?.image = UIImage(systemName: "photo")
                imageViews[index]?.contentMode = .center
                imageViews[index]?.tintColor = Theme.navy
            }
        }
    }
}
