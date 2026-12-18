//
//  MemoryDetailViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 07.12.2026.
//

import UIKit
import SafariServices

class MemoryDetailViewController: UIViewController {

// MARK: - outlets
    @IBOutlet private weak var photoImageView: UIImageView!
    // the photos of the memory side by side, they follow the finger when swiped
    @IBOutlet private weak var photoPager: PhotoPagerView!
    @IBOutlet private weak var photoCounterLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var dateTagButton: UIButton!
    @IBOutlet private weak var categoryTagButton: UIButton!
    @IBOutlet private weak var locationTagButton: UIButton!
    @IBOutlet private weak var memoryCardView: UIView!
    @IBOutlet private weak var memoryHeaderLabel: UILabel!
    @IBOutlet private weak var memoryTextLabel: UILabel!
    @IBOutlet private weak var aboutCardView: AboutPlaceCardView!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var memorySwitcherStackView: UIStackView!
    @IBOutlet private weak var previousMemoryButton: UIButton!
    @IBOutlet private weak var memoryCounterLabel: UILabel!
    @IBOutlet private weak var nextMemoryButton: UIButton!
    @IBOutlet private weak var addMemoryButton: UIButton!

// MARK: - data
    var place: Place?
    var onPlaceChanged: ((Place) -> Void)?
    
    var friendName = "Anara"

    // real Wikipedia by default. swap in `MockPlaceInfoService()` to work offline
    var service: any PlaceInfoLoading = WikiService()

    private var photoIndex = 0
    // which memory of the place is shown now (0 is the first one)
    private var memoryIndex = 0
    // true while the form is open for a new memory (Add), false for Edit
    private var isAddingMemory = false

    // the memory that is shown now. nil if there is no place or the index is out of range
    private var memory: Memory? {
        guard let place = place, memoryIndex < place.memories.count else { return nil }
        return place.memories[memoryIndex]
    }

    private var photoNames: [String] {
        memory?.photoNames ?? []
    }

// MARK: - lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        setUpStyle()
        setUpPhotoPager()
        showPlace()
        setUpAboutCard()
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
    private func showPlace() {
        guard let place = place, let memory = memory else { return }

        titleLabel.text = memory.title
        setTag(dateTagButton, title: memory.date.fullText)
        setTag(categoryTagButton, title: memory.categories.isEmpty ? "Memory" : memory.categories.map { $0.rawValue }.sorted().joined(separator: "/"))
        setTag(locationTagButton, title: place.location)
        memoryHeaderLabel.text = "\(friendName.uppercased())'S MEMORY"
        memoryTextLabel.text = memory.note

        showPhoto()
        updateFavoriteButton()
        updateMemorySwitcher()
    }

    // puts the edited memory in place of the old one, saves it and shows it again
    private func updateMemory(_ newMemory: Memory) {
        guard var updatedPlace = place else { return }
        if isAddingMemory {
            updatedPlace.memories.append(newMemory)
            memoryIndex = updatedPlace.memories.count - 1
        } else {
            guard memoryIndex < updatedPlace.memories.count else { return }
            updatedPlace.memories[memoryIndex] = newMemory
        }
        savePlace(updatedPlace)
    }

    // removes the shown memory and shows the one before it
    private func deleteShownMemory() {
        guard var updatedPlace = place,
              updatedPlace.memories.count > 1,
              memoryIndex < updatedPlace.memories.count else { return }
        updatedPlace.memories.remove(at: memoryIndex)
        memoryIndex = max(0, memoryIndex - 1)
        savePlace(updatedPlace)
    }

    // saves the memories in MemoryStore, shows the place again and tells the list or map
    private func savePlace(_ updatedPlace: Place) {
        MemoryStore.shared.saveMemories(updatedPlace.memories, of: updatedPlace)
        place = updatedPlace
        photoIndex = 0
        showPlace()
        onPlaceChanged?(updatedPlace)
    }

// MARK: - about this place (Wikipedia)
    // the card loads the text itself, the screen only opens the article
    private func setUpAboutCard() {
        aboutCardView.onOpenArticle = { [weak self] url in
            self?.present(SFSafariViewController(url: url), animated: true)
        }
        aboutCardView.load(wikipediaTitle: place?.wikipediaTitle, service: service)
    }

    // the pager lies on top of the photo image view (both are in the storyboard),
    // the image view under it shows the place's cover photo
    private func setUpPhotoPager() {
        photoPager.photoContentMode = .scaleAspectFill
        photoPager.onPageChanged = { [weak self] index in
            self?.photoIndex = index
            self?.updatePhotoCounter()
        }
        photoPager.onTap = { [weak self] in
            self?.openPhotoViewer()
        }
    }

    private func showPhoto() {
        if let place = place {
            photoImageView.image = PhotoStore.image(named: place.coverPhotoName)
        }
        // a memory without photos shows just the place's cover photo
        photoPager.isHidden = photoNames.isEmpty
        if !photoNames.isEmpty {
            photoPager.show(photoNames: photoNames, at: photoIndex)
        }
        updatePhotoCounter()
    }

    private func updatePhotoCounter() {
        photoCounterLabel.text = "\(photoIndex + 1)/\(photoNames.count)"
        photoCounterLabel.isHidden = photoNames.count < 2
    }

    // shows "Memory 2 of 3" and turns the arrows on or off
    private func updateMemorySwitcher() {
        let count = place?.memories.count ?? 0
        memorySwitcherStackView.isHidden = count < 2
        memoryCounterLabel.text = "Memory \(memoryIndex + 1) of \(count)"
        previousMemoryButton.isEnabled = memoryIndex > 0
        nextMemoryButton.isEnabled = memoryIndex < count - 1
    }

    // sets a tag's text but keeps its Montserrat font and keeps it on one line
    private func setTag(_ button: UIButton, title: String) {
        guard var config = button.configuration else { return }
        var attributes = AttributeContainer()
        attributes.font = Theme.text(12, weight: "Medium")
        config.attributedTitle = AttributedString(title, attributes: attributes)
        config.titleLineBreakMode = .byTruncatingTail
        button.configuration = config
    }

    private func updateFavoriteButton() {
        guard let place = place else { return }
        Theme.showHeart(on: favoriteButton, isFavorite: MemoryStore.shared.isFavorite(place))
    }
    
// MARK: - styling
    private func setUpStyle() {
        memoryCardView.layer.cornerRadius = 16
        favoriteButton.layer.cornerRadius = 28
        memoryCounterLabel.font = Theme.text(13, weight: "SemiBold")
        memoryCounterLabel.textColor = .white
        previousMemoryButton.tintColor = .white
        nextMemoryButton.tintColor = .white
    }

// MARK: - actions
    @IBAction private func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    @IBAction private func previousMemoryTapped(_ sender: UIButton) {
        guard memoryIndex > 0 else { return }
        memoryIndex -= 1
        photoIndex = 0
        photoPager.slideIn(from: .fromLeft)
        showPlace()
    }

    @IBAction private func nextMemoryTapped(_ sender: UIButton) {
        guard let place = place, memoryIndex < place.memories.count - 1 else { return }
        memoryIndex += 1
        photoIndex = 0
        photoPager.slideIn(from: .fromRight)
        showPlace()
    }

    @IBAction private func editTapped(_ sender: UIButton) {
        presentEditForm(for: memory)
    }

    // opens the same form, empty, to add a new memory to this place
    @IBAction private func addMemoryTapped(_ sender: UIButton) {
        presentEditForm(for: nil)
    }

    // one form for both: nil means a new memory, otherwise the shown one is edited
    private func presentEditForm(for memory: Memory?) {
        let storyboard = UIStoryboard(name: "EditMemory", bundle: nil)
        guard let editVC = storyboard.instantiateViewController(withIdentifier: "EditMemoryViewController") as? EditMemoryViewController else {
            return
        }
        isAddingMemory = memory == nil
        editVC.memory = memory
        editVC.canDelete = memory != nil && (place?.memories.count ?? 0) > 1
        editVC.delegate = self
        present(editVC, animated: true)
    }

    @IBAction private func favoriteTapped(_ sender: UIButton) {
        guard let place = place else { return }
        MemoryStore.shared.toggleFavorite(place)
        Haptics.tap()
        updateFavoriteButton()
    }

    
    @IBAction private func shareTapped(_ sender: UIButton) {
        guard let place = place, let memory = memory else { return }
        var items: [Any] = ["\(memory.title), \(place.location): \(memory.note)"]
        // the photo that is open now, or the cover if the memory has no photos
        if photoIndex < photoNames.count, let photo = PhotoStore.image(named: photoNames[photoIndex]) {
            items.append(photo)
        } else if let photo = photoImageView.image {
            items.append(photo)
        }
        let shareSheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
        present(shareSheet, animated: true)
    }

    @IBAction private func photoTapped(_ sender: UITapGestureRecognizer) {
        openPhotoViewer()
    }

    // tap on the photo opens it full screen, starting from the same photo
    private func openPhotoViewer() {
        guard let place = place, let memory = memory, !photoNames.isEmpty else { return }
        let storyboard = UIStoryboard(name: "PhotoViewer", bundle: nil)
        guard let viewerVC = storyboard.instantiateViewController(withIdentifier: "PhotoViewerViewController") as? PhotoViewerViewController else {
            return
        }
        viewerVC.photoNames = photoNames
        viewerVC.photoIndex = photoIndex
        viewerVC.caption = "\(memory.title)\n\(place.location) · \(memory.date.fullText)"
        viewerVC.onClose = { [weak self] index in
            self?.photoIndex = index
            self?.showPhoto()
        }
        viewerVC.modalPresentationStyle = .fullScreen
        present(viewerVC, animated: true)
    }

}

// MARK: - EditMemoryViewControllerDelegate

extension MemoryDetailViewController: EditMemoryViewControllerDelegate {

    func didSaveMemory(_ memory: Memory) {
        updateMemory(memory)
    }

    func didDeleteMemory() {
        deleteShownMemory()
    }
}
