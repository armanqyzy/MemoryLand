//
//  PhotoViewerViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 12.12.2026.
//

import UIKit

// full screen photo viewer: swipe between photos
class PhotoViewerViewController: UIViewController {

// MARK: - outlets
    @IBOutlet private weak var photoImageView: UIImageView!
    // paging photos with zoom, on top of the image view (both in the storyboard)
    @IBOutlet private weak var photoPager: PhotoPagerView!
    @IBOutlet private weak var counterLabel: UILabel!
    @IBOutlet private weak var captionLabel: UILabel!
    @IBOutlet private weak var thumbnailsScrollView: UIScrollView!
    @IBOutlet private weak var thumbnailsStackView: UIStackView!

// data (passed forward from the detail screen)
    var photoNames: [String] = []
    var photoIndex = 0
    var caption = ""
    // called on close with the photo that was open, so detail shows the same one
    var onClose: ((Int) -> Void)?

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

// MARK: - lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        captionLabel.numberOfLines = 0

        captionLabel.text = caption
        setUpPhotoPager()
        addThumbnails()
        photoPager.show(photoNames: photoNames, at: photoIndex)
        showPhoto()
    }

// MARK: - showing data
    private func setUpPhotoPager() {
        photoImageView.image = nil
        photoPager.photoContentMode = .scaleAspectFit
        photoPager.allowsZoom = true
        photoPager.onPageChanged = { [weak self] index in
            self?.photoIndex = index
            self?.showPhoto()
        }
    }

    // updates the counter and the thumbnails for the open photo
    private func showPhoto() {
        guard !photoNames.isEmpty else { return }
        counterLabel.text = "\(photoIndex + 1) of \(photoNames.count)"
        updateThumbnails()
    }

    // one small button for each photo. the button's tag is the photo's index
    private func addThumbnails() {
        for (index, name) in photoNames.enumerated() {
            let button = ThumbnailButton(type: .custom)
            button.setImage(PhotoStore.image(named: name), for: .normal)
            button.imageView?.contentMode = .scaleAspectFill
            button.contentHorizontalAlignment = .fill
            button.contentVerticalAlignment = .fill
            button.clipsToBounds = true
            button.layer.cornerRadius = 8
            button.layer.borderColor = Theme.rust.cgColor
            button.tag = index
            button.addTarget(self, action: #selector(thumbnailTapped(_:)), for: .touchUpInside)
            thumbnailsStackView.addArrangedSubview(button)
        }
        // with one photo there is nothing to switch, so no thumbnails
        thumbnailsScrollView.isHidden = photoNames.count < 2
    }

    // the open photo gets a rust border, the others are a bit faded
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

// MARK: - actions
    @IBAction private func closeTapped(_ sender: UIButton) {
        onClose?(photoIndex)
        dismiss(animated: true)
    }

    @objc private func thumbnailTapped(_ sender: UIButton) {
        photoIndex = sender.tag
        photoPager.scroll(to: photoIndex, animated: true)
        showPhoto()
    }
}
