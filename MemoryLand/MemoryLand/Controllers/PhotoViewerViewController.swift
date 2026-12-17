//
//  PhotoViewerViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 12.12.2026.
//

import UIKit

/// Full screen photo viewer: swipe between photos, counter, caption and thumbnails.
class PhotoViewerViewController: UIViewController {

// Outlets
    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var counterLabel: UILabel!
    @IBOutlet private weak var captionLabel: UILabel!
    @IBOutlet private weak var thumbnailsScrollView: UIScrollView!
    @IBOutlet private weak var thumbnailsStackView: UIStackView!

// Data (passed forward from the detail screen)
    var photoNames: [String] = []
    var photoIndex = 0
    var caption = ""
    /// Called on close with the photo that was open, so detail shows the same one.
    var onClose: ((Int) -> Void)?

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

// Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        captionLabel.numberOfLines = 0

        captionLabel.text = caption
        addThumbnails()
        showPhoto()
    }

// Showing data
    private func showPhoto() {
        guard !photoNames.isEmpty else { return }
        photoImageView.image = PhotoStore.image(named: photoNames[photoIndex])
        counterLabel.text = "\(photoIndex + 1) of \(photoNames.count)"
        updateThumbnails()
    }

    /// One small button for each photo. The button's tag is the photo's index.
    private func addThumbnails() {
        for (index, name) in photoNames.enumerated() {
            let button = UIButton(type: .custom)
            button.setImage(PhotoStore.image(named: name), for: .normal)
            button.imageView?.contentMode = .scaleAspectFill
            button.contentHorizontalAlignment = .fill
            button.contentVerticalAlignment = .fill
            button.clipsToBounds = true
            button.layer.cornerRadius = 8
            button.layer.borderColor = Theme.rust.cgColor
            button.tag = index
            button.widthAnchor.constraint(equalToConstant: 56).isActive = true
            button.addTarget(self, action: #selector(thumbnailTapped(_:)), for: .touchUpInside)
            thumbnailsStackView.addArrangedSubview(button)
        }
        // With one photo there is nothing to switch, so no thumbnails
        thumbnailsScrollView.isHidden = photoNames.count < 2
    }

    /// The open photo gets a rust border, the others are a bit faded.
    private func updateThumbnails() {
        for case let button as UIButton in thumbnailsStackView.arrangedSubviews {
            let isCurrent = button.tag == photoIndex
            button.layer.borderWidth = isCurrent ? 2 : 0
            button.alpha = isCurrent ? 1 : 0.5
            if isCurrent {
                thumbnailsScrollView.scrollRectToVisible(button.frame, animated: true)
            }
        }
    }

// Actions
    @IBAction private func closeTapped(_ sender: UIButton) {
        onClose?(photoIndex)
        dismiss(animated: true)
    }

    @IBAction private func photoSwipedLeft(_ sender: UISwipeGestureRecognizer) {
        guard photoIndex < photoNames.count - 1 else { return }
        photoIndex += 1
        slidePhoto(from: .fromRight)
        showPhoto()
    }

    @IBAction private func photoSwipedRight(_ sender: UISwipeGestureRecognizer) {
        guard photoIndex > 0 else { return }
        photoIndex -= 1
        slidePhoto(from: .fromLeft)
        showPhoto()
    }

    /// The new photo slides in from the side, like in the Photos app.
    /// Next photo comes from the right, previous one from the left.
    private func slidePhoto(from side: CATransitionSubtype) {
        let transition = CATransition()
        transition.type = .push
        transition.subtype = side
        transition.duration = 0.3
        transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        photoImageView.layer.add(transition, forKey: "slide")
    }


    @objc private func thumbnailTapped(_ sender: UIButton) {
        // fade between photos when a small picture below is tapped
        UIView.transition(with: photoImageView, duration: 0.25, options: .transitionCrossDissolve) {
            self.photoIndex = sender.tag
            self.showPhoto()
        }
    }
}
