//
//  MemoryDetailViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 07.12.2026.
//

import UIKit
import SafariServices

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
    @IBOutlet private weak var aboutTextLabel: UILabel!
    @IBOutlet private weak var readOnWikipediaButton: UIButton!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var memorySwitcherStackView: UIStackView!
    @IBOutlet private weak var previousMemoryButton: UIButton!
    @IBOutlet private weak var memoryCounterLabel: UILabel!
    @IBOutlet private weak var nextMemoryButton: UIButton!
    @IBOutlet private weak var addMemoryButton: UIButton!

// Data
    var place: Place?
    /// Called when the place changes here, so the list can update too.
    var onPlaceChanged: ((Place) -> Void)?
    
    var friendName = "Anara"

    /// Real Wikipedia by default. Swap in `MockPlaceInfoService()` to work offline.
    var service: any PlaceInfoLoading = WikiService()

    private var photoIndex = 0
    /// The photos of the memory side by side, they follow the finger when swiped.
    private let photoPager = PhotoPagerView()
    /// Which memory of the place is shown now (0 is the first one).
    private var memoryIndex = 0
    /// True while the form is open for a new memory (Add), false for Edit.
    private var isAddingMemory = false

    /// What Wikipedia said about the place, for the "About this place" card.
    private var placeInfo: PlaceInfo?

    private var aboutState: ScreenState = .loading {
        didSet { renderAbout() }
    }

    /// The memory that is shown now. Nil if there is no place or the index is out of range.
    private var memory: Memory? {
        guard let place = place, memoryIndex < place.memories.count else { return nil }
        return place.memories[memoryIndex]
    }

    private var photoNames: [String] {
        memory?.photoNames ?? []
    }

// Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        setUpStyle()
        setUpPhotoPager()
        showPlace()
        loadAbout()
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
        setTag(categoryTagButton, title: memory.categories.isEmpty ? "Memory" : memory.categories.map { $0.rawValue }.sorted().joined(separator: "/"))
        setTag(locationTagButton, title: place.location)
        memoryHeaderLabel.text = "\(friendName.uppercased())'S MEMORY"
        memoryTextLabel.text = memory.note

        showPhoto()
        updateFavoriteButton()
        updateMemorySwitcher()
    }

    /// Puts the edited memory in place of the old one, saves it and shows it again.
    /// Puts a new memory at the end, or the edited one in place of the shown one,
    /// saves the whole list and shows it.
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

    /// Removes the shown memory and shows the one before it.
    private func deleteShownMemory() {
        guard var updatedPlace = place,
              updatedPlace.memories.count > 1,
              memoryIndex < updatedPlace.memories.count else { return }
        updatedPlace.memories.remove(at: memoryIndex)
        memoryIndex = max(0, memoryIndex - 1)
        savePlace(updatedPlace)
    }

    /// Saves the memories in MemoryStore, shows the place again and tells the list or map.
    private func savePlace(_ updatedPlace: Place) {
        MemoryStore.shared.saveMemories(updatedPlace.memories, of: updatedPlace)
        place = updatedPlace
        photoIndex = 0
        showPlace()
        onPlaceChanged?(updatedPlace)
    }

// About this place (Wikipedia)
    /// Asks Wikipedia about the place. The service calls back on the main thread.
    private func loadAbout() {
        guard let title = place?.wikipediaTitle else {
            aboutCardView.isHidden = true
            return
        }
        aboutState = .loading
        service.loadInfo(for: title) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let info):
                self.placeInfo = info
                self.aboutState = .loaded
            case .failure:
                self.placeInfo = nil
                self.aboutState = .error
            }
        }
    }

    private func renderAbout() {
        aboutCardView.isHidden = false
        switch aboutState {
        case .loading:
            aboutTextLabel.text = "Loading info from Wikipedia…"
            setReadButton(title: "Read on Wikipedia", isHidden: true)
        case .loaded:
            aboutTextLabel.text = placeInfo?.extract
            setReadButton(title: "Read on Wikipedia", isHidden: placeInfo?.pageURL == nil)
        case .empty, .error:
            aboutTextLabel.text = "Couldn't load info about this place. Your memory is still saved."
            setReadButton(title: "Try again", isHidden: false)
        }
    }

    /// Changes the link under the text but keeps its Montserrat font.
    private func setReadButton(title: String, isHidden: Bool) {
        readOnWikipediaButton.isHidden = isHidden
        guard var config = readOnWikipediaButton.configuration else { return }
        config.title = title
        readOnWikipediaButton.configuration = config
    }

    /// The pager lies exactly on top of the photo image view from the storyboard.
    /// The image view stays under it and shows the place's cover photo.
    private func setUpPhotoPager() {
        guard let photoArea = photoImageView.superview else { return }
        photoPager.photoContentMode = .scaleAspectFill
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
        // the counter is in the storyboard under the pager, so bring it up
        photoCounterLabel.superview?.bringSubviewToFront(photoCounterLabel)
    }

    /// Shows "Memory 2 of 3" and turns the arrows on or off.
    /// A place with one memory doesn't need the row, so it is hidden.
    private func updateMemorySwitcher() {
        let count = place?.memories.count ?? 0
        memorySwitcherStackView.isHidden = count < 2
        memoryCounterLabel.text = "Memory \(memoryIndex + 1) of \(count)"
        previousMemoryButton.isEnabled = memoryIndex > 0
        nextMemoryButton.isEnabled = memoryIndex < count - 1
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
        let isFavorite = MemoryStore.shared.isFavorite(place)
        config.image = UIImage(systemName: isFavorite ? "heart.fill" : "heart")
        favoriteButton.configuration = config
        favoriteButton.accessibilityLabel = isFavorite ? "Remove from favorites" : "Add to favorites"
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
        memoryCounterLabel.font = Theme.text(13, weight: "SemiBold")
        memoryCounterLabel.textColor = .white
        previousMemoryButton.tintColor = .white
        nextMemoryButton.tintColor = .white
    }

// Actions
    @IBAction private func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    @IBAction private func previousMemoryTapped(_ sender: UIButton) {
        guard memoryIndex > 0 else { return }
        memoryIndex -= 1
        photoIndex = 0
        slidePhoto(from: .fromLeft)
        showPlace()
    }

    @IBAction private func nextMemoryTapped(_ sender: UIButton) {
        guard let place = place, memoryIndex < place.memories.count - 1 else { return }
        memoryIndex += 1
        photoIndex = 0
        slidePhoto(from: .fromRight)
        showPlace()
    }

    @IBAction private func editTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "EditMemory", bundle: nil)
        guard let editVC = storyboard.instantiateViewController(withIdentifier: "EditMemoryViewController") as? EditMemoryViewController else {
            return
        }
        isAddingMemory = false
        editVC.memory = memory
        editVC.canDelete = (place?.memories.count ?? 0) > 1
        editVC.delegate = self
        present(editVC, animated: true)
    }

    /// Opens the same form, empty, to add a new memory to this place.
    @IBAction private func addMemoryTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "EditMemory", bundle: nil)
        guard let editVC = storyboard.instantiateViewController(withIdentifier: "EditMemoryViewController") as? EditMemoryViewController else {
            return
        }
        isAddingMemory = true
        editVC.memory = nil
        editVC.delegate = self
        present(editVC, animated: true)
    }

    @IBAction private func favoriteTapped(_ sender: UIButton) {
        guard let place = place else { return }
        MemoryStore.shared.toggleFavorite(place)
        Haptics.tap()
        updateFavoriteButton()
    }

    /// Opens the Wikipedia article. If the info didn't load, the same button tries again.
    @IBAction private func readOnWikipediaTapped(_ sender: UIButton) {
        if aboutState == .error {
            loadAbout()
            return
        }
        guard let url = placeInfo?.pageURL else { return }
        present(SFSafariViewController(url: url), animated: true)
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

    /// Tap on the photo opens it full screen, starting from the same photo.
    private func openPhotoViewer() {
        guard let place = place, let memory = memory, !photoNames.isEmpty else { return }
        let storyboard = UIStoryboard(name: "PhotoViewer", bundle: nil)
        guard let viewerVC = storyboard.instantiateViewController(withIdentifier: "PhotoViewerViewController") as? PhotoViewerViewController else {
            return
        }
        viewerVC.photoNames = photoNames
        viewerVC.photoIndex = photoIndex
        viewerVC.caption = "\(memory.title)\n\(place.location) · \(formatted(memory.date))"
        viewerVC.onClose = { [weak self] index in
            self?.photoIndex = index
            self?.showPhoto()
        }
        viewerVC.modalPresentationStyle = .fullScreen
        present(viewerVC, animated: true)
    }

    /// When the memory changes, its photos slide in from the side.
    /// Next memory comes from the right, previous one from the left.
    private func slidePhoto(from side: CATransitionSubtype) {
        let transition = CATransition()
        transition.type = .push
        transition.subtype = side
        transition.duration = 0.3
        transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        photoPager.layer.add(transition, forKey: "slide")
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
