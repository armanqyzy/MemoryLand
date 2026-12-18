//
//  AttractionDetailViewController.swift
//  MemoryLand
//
//  Created by Louay Ziani on 13.12.2026.
//

import UIKit
import Kingfisher
import SafariServices

// detail screen of a Discover attraction
class AttractionDetailViewController: UIViewController {

// MARK: - outlets
    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var aboutCardView: UIView!
    @IBOutlet private weak var aboutTextLabel: UILabel!
    @IBOutlet private weak var readOnWikipediaButton: UIButton!
    @IBOutlet private weak var favoriteButton: UIButton!

// MARK: - data
    // what Wikipedia sent for this attraction. set by the Discover screen before it pushes this one
    var info: PlaceInfo?

// MARK: - lifecycle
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

// MARK: - showing data
    private func showInfo() {
        guard let info = info else { return }

        titleLabel.text = info.title

        // wikipedia's one-line description, e.g. "Monument in New York City". not every article has one
        let shortDescription = info.shortDescription ?? ""
        subtitleLabel.text = shortDescription
        subtitleLabel.isHidden = shortDescription.isEmpty

        aboutTextLabel.text = info.extract
        readOnWikipediaButton.isHidden = info.pageURL == nil

        showPhoto(of: info)
        updateFavoriteButton()
    }

    // shows the small photo first, then swaps in the sharper one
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
        // the picture is scaled down to the size of the photo area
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

    private func updateFavoriteButton() {
        guard let info = info else { return }
        Theme.showHeart(on: favoriteButton, isFavorite: MemoryStore.shared.isFavorite(info))
    }

    private func showPhotoPlaceholder() {
        photoImageView.image = UIImage(systemName: "photo")
        photoImageView.contentMode = .center
        photoImageView.tintColor = Theme.navy
    }

// MARK: - styling
    private func setUpStyle() {
        aboutCardView.layer.cornerRadius = 16
        favoriteButton.layer.cornerRadius = 28
    }

// MARK: - actions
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
