//
//  AttractionDetailViewController.swift
//  MemoryLand
//
//  Created by Louay Ziani on 13.12.2026.
//

import UIKit
import Kingfisher
import SafariServices

/// Detail screen of a Discover attraction: photo, title, Wikipedia description,
/// "Read on Wikipedia", a heart and Share.
/// The `PlaceInfo` is passed forward from the Discover list, so nothing is loaded again here.
class AttractionDetailViewController: UIViewController {

// Outlets
    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var aboutCardView: UIView!
    @IBOutlet private weak var aboutTextLabel: UILabel!
    @IBOutlet private weak var readOnWikipediaButton: UIButton!
    @IBOutlet private weak var favoriteButton: UIButton!

// Data
    /// What Wikipedia sent for this attraction. Set by the Discover screen before it pushes this one.
    var info: PlaceInfo?

// Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpStyle()
        showInfo()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

// Showing data
    private func showInfo() {
        guard let info = info else { return }

        titleLabel.text = info.title

        // Wikipedia's one-line description, e.g. "Monument in New York City". Not every article has one.
        let shortDescription = info.shortDescription ?? ""
        subtitleLabel.text = shortDescription
        subtitleLabel.isHidden = shortDescription.isEmpty

        aboutTextLabel.text = info.extract
        readOnWikipediaButton.isHidden = info.pageURL == nil

        showPhoto(of: info)
        updateFavoriteButton()
    }

    /// Shows the small photo first (the list already downloaded it, so it appears at once),
    /// then swaps in the sharper one. If the sharper one fails, the small one stays.
    private func showPhoto(of info: PlaceInfo) {
        photoImageView.backgroundColor = Theme.lavender

        guard let thumbnailURL = info.imageURL else {
            showPhotoPlaceholder()
            return
        }

        photoImageView.contentMode = .scaleAspectFill
        photoImageView.kf.setImage(with: thumbnailURL, completionHandler: { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                self.loadSharperPhoto(of: info)
            case .failure(let error):
                if !error.isTaskCancelled {
                    self.showPhotoPlaceholder()
                }
            }
        })
    }

    private func loadSharperPhoto(of info: PlaceInfo) {
        guard let largeURL = info.largeImageURL, largeURL != info.imageURL else { return }
        // The picture is scaled down to the size of the photo area, so it doesn't use more memory than needed.
        let size = photoImageView.bounds.size == .zero ? CGSize(width: 393, height: 320) : photoImageView.bounds.size
        photoImageView.kf.setImage(
            with: largeURL,
            options: [
                .processor(DownsamplingImageProcessor(size: size)),
                .scaleFactor(traitCollection.displayScale),
                .keepCurrentImageWhileLoading,
                .transition(.fade(0.2))
            ]
        )
    }

    private func showPhotoPlaceholder() {
        photoImageView.image = UIImage(systemName: "photo")
        photoImageView.contentMode = .center
        photoImageView.tintColor = Theme.navy
    }

    private func updateFavoriteButton() {
        guard let info = info, var config = favoriteButton.configuration else { return }
        let isFavorite = MemoryStore.shared.isFavorite(info)
        config.image = UIImage(systemName: isFavorite ? "heart.fill" : "heart")
        favoriteButton.configuration = config
        favoriteButton.accessibilityLabel = isFavorite ? "Remove from favorites" : "Add to favorites"
    }

// Styling
    private func setUpStyle() {
        aboutCardView.layer.cornerRadius = 16
        favoriteButton.layer.cornerRadius = 28
    }

// Actions
    @IBAction private func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    @IBAction private func favoriteTapped(_ sender: UIButton) {
        guard let info = info else { return }
        MemoryStore.shared.toggleFavorite(info)
        Haptics.tap()
        updateFavoriteButton()
    }

    @IBAction private func shareTapped(_ sender: UIButton) {
        guard let info = info else { return }

        var items: [Any] = []
        if let shortDescription = info.shortDescription, !shortDescription.isEmpty {
            items.append("\(info.title): \(shortDescription)")
        } else {
            items.append(info.title)
        }
        if let url = info.pageURL {
            items.append(url)
        }
        if let photo = photoImageView.image, photoImageView.contentMode != .center {
            items.append(photo)
        }

        let shareSheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
        shareSheet.popoverPresentationController?.sourceView = sender
        present(shareSheet, animated: true)
    }

    @IBAction private func readOnWikipediaTapped(_ sender: UIButton) {
        guard let url = info?.pageURL else { return }
        present(SFSafariViewController(url: url), animated: true)
    }
}
