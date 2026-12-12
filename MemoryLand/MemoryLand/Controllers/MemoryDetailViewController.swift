//
//  MemoryDetailViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 07.12.2026.
//

import UIKit

class MemoryDetailViewController: UIViewController {

// Outlets
    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var photoCounterLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var dateTagButton: UIButton!
    @IBOutlet private weak var categoryTagButton: UIButton!
    @IBOutlet private weak var locationTagButton: UIButton!
    @IBOutlet private weak var memoryCardView: UIView!
    @IBOutlet private weak var memoryHeaderLabel: UILabel!
    @IBOutlet private weak var memoryTextLabel: UILabel!
    @IBOutlet private weak var aboutCardView: UIView!
    @IBOutlet private weak var favoriteButton: UIButton!

// Data
    var place: Place?
    /// Called when the place changes here, so the list can update too.
    var onPlaceChanged: ((Place) -> Void)?
    
    var friendName = "Anara"

    private var photoIndex = 0

    private var memory: Memory? {
        place?.memories.first
    }

    private var photoNames: [String] {
        memory?.photoNames ?? []
    }

// Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setUpStyle()
        showPlace()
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
    private func showPlace() {
        guard let place = place, let memory = memory else { return }

        titleLabel.text = memory.title
        setTag(dateTagButton, title: formatted(memory.date))
        setTag(categoryTagButton, title: memory.categories.first?.rawValue ?? "Memory")
        setTag(locationTagButton, title: place.location)
        memoryHeaderLabel.text = "\(friendName.uppercased())'S MEMORY"
        memoryTextLabel.text = memory.note

//LOUAY FILL THIS AFTER (i think on dec 12th)
        aboutCardView.isHidden = true
        showPhoto()
        updateFavoriteButton()
    }

    /// Puts the edited memory in place of the old one and shows it again.
    private func updateMemory(_ newMemory: Memory) {
        guard place?.memories.isEmpty == false else { return }
        place?.memories[0] = newMemory
        photoIndex = 0
        showPlace()
        if let place = place {
            onPlaceChanged?(place)
        }
    }

    private func showPhoto() {
        guard !photoNames.isEmpty else {
            photoCounterLabel.isHidden = true
            return
        }
        photoImageView.image = PhotoStore.image(named: photoNames[photoIndex])
        photoCounterLabel.text = "\(photoIndex + 1)/\(photoNames.count)"
        photoCounterLabel.isHidden = photoNames.count < 2
    }

    /// Sets a tag's text but keeps its Montserrat font and keeps it on one line.
    private func setTag(_ button: UIButton, title: String) {
        guard var config = button.configuration else { return }
        var attributes = AttributeContainer()
        attributes.font = Theme.text(12, weight: "Medium")
        config.attributedTitle = AttributedString(title, attributes: attributes)
        config.titleLineBreakMode = .byTruncatingTail
        button.configuration = config
    }

    private func updateFavoriteButton() {
        guard let place = place, var config = favoriteButton.configuration else { return }
        let imageName = FavoritesStore.shared.isFavorite(place) ? "heart.fill" : "heart"
        config.image = UIImage(systemName: imageName)
        favoriteButton.configuration = config
    }
    
    private func formatted(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: date)
    }

//Styling
    private func setUpStyle() {
        memoryCardView.layer.cornerRadius = 16
        aboutCardView.layer.cornerRadius = 16
        favoriteButton.layer.cornerRadius = 28
    }

// Actions
    @IBAction private func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    @IBAction private func editTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "EditMemory", bundle: nil)
        guard let editVC = storyboard.instantiateViewController(withIdentifier: "EditMemoryViewController") as? EditMemoryViewController else {
            return
        }
        editVC.memory = memory
        editVC.delegate = self
        present(editVC, animated: true)
    }

    @IBAction private func favoriteTapped(_ sender: UIButton) {
        guard let place = place else { return }
        FavoritesStore.shared.toggle(place)
        updateFavoriteButton()
    }
    
    @IBAction private func shareTapped(_ sender: UIButton) {
        guard let place = place, let memory = memory else { return }
        var items: [Any] = ["\(memory.title), \(place.location): \(memory.note)"]
        if let photo = photoImageView.image {
            items.append(photo)
        }
        let shareSheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
        present(shareSheet, animated: true)
    }

    /// Tap on the photo opens it full screen, starting from the same photo.
    @IBAction private func photoTapped(_ sender: UITapGestureRecognizer) {
        guard let place = place, let memory = memory, !photoNames.isEmpty else { return }
        let storyboard = UIStoryboard(name: "PhotoViewer", bundle: nil)
        guard let viewerVC = storyboard.instantiateViewController(withIdentifier: "PhotoViewerViewController") as? PhotoViewerViewController else {
            return
        }
        viewerVC.photoNames = photoNames
        viewerVC.photoIndex = photoIndex
        viewerVC.caption = "\(memory.title), \(place.location)"
        viewerVC.onClose = { [weak self] index in
            self?.photoIndex = index
            self?.showPhoto()
        }
        viewerVC.modalPresentationStyle = .fullScreen
        present(viewerVC, animated: true)
    }

    @IBAction private func photoSwipedLeft(_ sender: UISwipeGestureRecognizer) {
        guard photoIndex < photoNames.count - 1 else { return }
        photoIndex += 1
        showPhoto()
    }

    @IBAction private func photoSwipedRight(_ sender: UISwipeGestureRecognizer) {
        guard photoIndex > 0 else { return }
        photoIndex -= 1
        showPhoto()
    }
}
    extension MemoryDetailViewController: EditMemoryViewControllerDelegate {

        func didSaveMemory(_ memory: Memory) {
            updateMemory(memory)
        }
    }
    
/*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */


