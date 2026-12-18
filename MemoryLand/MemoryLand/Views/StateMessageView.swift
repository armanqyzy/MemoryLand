//
//  StateMessageView.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import UIKit

// the message in the middle of a list when there is nothing to show (empty or error).
// the places list and Discover both use it, the layout is in their storyboards
class StateMessageView: UIView {

    // MARK: - outlets

    @IBOutlet private weak var iconContainer: UIView!
    @IBOutlet private weak var iconView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        setUpStyle()
    }

    // MARK: - showing data

    // icon is an SF Symbol name. the retry button is shown only when trying again can help
    func show(icon: String, title: String, message: String, canRetry: Bool) {
        iconView.image = UIImage(systemName: icon)
        titleLabel.text = title
        messageLabel.text = message
        retryButton.isHidden = !canRetry
    }

    // MARK: - styling

    private func setUpStyle() {
        iconContainer.backgroundColor = UIColor(named: "TagBackground") ?? Theme.lavender
        iconContainer.layer.cornerRadius = 36
        iconView.tintColor = Theme.favoritesRed
        iconView.contentMode = .scaleAspectFit

        titleLabel.font = Theme.text(18, weight: "Bold")
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        messageLabel.font = Theme.text(14)
        messageLabel.textColor = Theme.lavender
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center

        var retryConfig = UIButton.Configuration.filled()
        retryConfig.title = "Try again"
        retryConfig.baseBackgroundColor = Theme.rust
        retryConfig.baseForegroundColor = .white
        retryConfig.cornerStyle = .capsule
        retryConfig.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 28, bottom: 10, trailing: 28)
        retryButton.configuration = retryConfig
        retryButton.accessibilityHint = "Load the list again"
    }
}
