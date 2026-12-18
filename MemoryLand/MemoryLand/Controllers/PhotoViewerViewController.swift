//
//  PhotoViewerViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 12.12.2026.
//

import UIKit

// full screen photo viewer: swipe between photos
class PhotoViewerViewController: UIViewController {

// outlets
    @IBOutlet private weak var photoImageView: UIImageView!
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

    // paging photos with zoom, placed on top of the storyboard's image view
    private let photoPager = PhotoPagerView()

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

// lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        captionLabel.numberOfLines = 0

        captionLabel.text = caption
        setUpPhotoPager()
        addThumbnails()
        photoPager.show(photoNames: photoNames, at: photoIndex)
        showPhoto()
    }

// showing data
    private func setUpPhotoPager() {
        guard let photoArea = photoImageView.superview else { return }
        photoImageView.image = nil
        photoPager.photoContentMode = .scaleAspectFit
        photoPager.allowsZoom = true
        photoPager.translatesAutoresizingMaskIntoConstraints = false
        photoArea.insertSubview(photoPager, aboveSubview: photoImageView)
        NSLayoutConstraint.activate([
            photoPager.topAnchor.constraint(equalTo: photoImageView.topAnchor),
            photoPager.bottomAnchor.constraint(equalTo: photoImageView.bottomAnchor),
            photoPager.leadingAnchor.constraint(equalTo: photoImageView.leadingAnchor),
            photoPager.trailingAnchor.constraint(equalTo: photoImageView.trailingAnchor)
        ])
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

// actions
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
