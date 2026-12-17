//
//  PlacesListViewController.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import UIKit

class PlacesListViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var backgroundImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var segmentedControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var filterBarButton: UIBarButtonItem!

    @IBOutlet private weak var stateView: UIView!
    @IBOutlet private weak var stateIconContainer: UIView!
    @IBOutlet private weak var stateIconView: UIImageView!
    @IBOutlet private weak var stateTitleLabel: UILabel!
    @IBOutlet private weak var stateMessageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Data

    /// Whose places are shown. The Friends/Map screens can set this before pushing.
    var friend: Friend = SampleData.anara

    private var visiblePlaces: [Place] = []
    private var filterOptions = PlaceFilterOptions()

    private var screenState: ScreenState = .loading {
        didSet { render() }
    }

    private let skeletonRowCount = 3

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setUpStyle()
        tableView.delegate = self
        tableView.dataSource = self
        loadPlaces()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // heart can change on memory detail screen so refresh the list
        if screenState == .loaded || screenState == .empty {
            applyFilters()
        }
    }

    // MARK: - Loading and filtering

    /// Stand-in for the Wikipedia request: skeleton rows first, then the list.
    private func loadPlaces() {
        screenState = .loading
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.applyFilters()
        }
    }

    private func applyFilters() {
        visiblePlaces = PlaceFiltering.apply(options: filterOptions, to: friend.places)
        screenState = visiblePlaces.isEmpty ? .empty : .loaded
    }

    private func toggleFavorite(_ place: Place) {
        MemoryStore.shared.toggleFavorite(place)
        Haptics.tap()
        applyFilters()
    }
  
    /// Puts the edited place in place of the old one, found by its id.
    private func replacePlace(_ changedPlace: Place) {
        guard let index = friend.places.firstIndex(where: { $0.id == changedPlace.id }) else { return }
        friend.places[index] = changedPlace
        applyFilters()
    }

    // MARK: - Rendering

    private func render() {
        titleLabel.text = "\(friend.name)'s memories"

        var showsList = false
        var controlsEnabled = false

        switch screenState {
        case .loading:
            showsList = true
            subtitleLabel.text = "Loading places from Wikipedia…"
        case .loaded:
            showsList = true
            controlsEnabled = true
            let count = visiblePlaces.count
            subtitleLabel.text = "\(count) places · descriptions from Wikipedia"
        case .empty:
            controlsEnabled = true
            titleLabel.text = "\(friend.name)'s places"
            subtitleLabel.text = "\(friend.places.count) places · descriptions from Wikipedia"
            let hasFavorites = friend.places.contains { MemoryStore.shared.isFavorite($0) }
            if filterOptions.favoritesOnly && !hasFavorites {
                showStateMessage(icon: "heart",
                                 title: "No favorites yet",
                                 message: "Tap the heart on a place you loved, and it will show up here.",
                                 canRetry: false)
            } else {
                showStateMessage(icon: "line.3.horizontal.decrease.circle",
                                 title: "No matching places",
                                 message: "Try changing or resetting your filters.",
                                 canRetry: false)
            }
        case .error:
            titleLabel.text = "\(friend.name)'s places"
            subtitleLabel.text = ""
            showStateMessage(icon: "wifi.slash",
                             title: "Couldn't load place info",
                             message: "Check your connection and try again. Your saved memories are still here.",
                             canRetry: true)
        }

        tableView.isHidden = !showsList
        stateView.isHidden = showsList
        segmentedControl.isEnabled = controlsEnabled
        filterBarButton.isEnabled = controlsEnabled
        tableView.reloadData()
    }

    private func showStateMessage(icon: String, title: String, message: String, canRetry: Bool) {
        stateIconView.image = UIImage(systemName: icon)
        stateTitleLabel.text = title
        stateMessageLabel.text = message
        retryButton.isHidden = !canRetry
    }

    // MARK: - Styling

    private func setUpStyle() {
        titleLabel.font = Theme.title(26)
        titleLabel.textColor = .white
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.6

        subtitleLabel.font = Theme.text(13)
        subtitleLabel.textColor = Theme.lavender

        segmentedControl.backgroundColor = Theme.favoritesRed
        segmentedControl.selectedSegmentTintColor = .white
        segmentedControl.setTitleTextAttributes(
            [.foregroundColor: UIColor.white, .font: Theme.text(14, weight: "Medium")],
            for: .normal)
        segmentedControl.setTitleTextAttributes(
            [.foregroundColor: Theme.titleDark, .font: Theme.text(14, weight: "Medium")],
            for: .selected)

        tableView.backgroundColor = .clear
        tableView.showsVerticalScrollIndicator = false

        stateIconContainer.backgroundColor = UIColor(named: "TagBackground") ?? Theme.lavender
        stateIconContainer.layer.cornerRadius = 36
        stateIconView.tintColor = Theme.favoritesRed
        stateIconView.contentMode = .scaleAspectFit

        stateTitleLabel.font = Theme.text(18, weight: "Bold")
        stateTitleLabel.textColor = .white
        stateMessageLabel.font = Theme.text(14)
        stateMessageLabel.textColor = Theme.lavender
        stateMessageLabel.numberOfLines = 0

        var retryConfig = UIButton.Configuration.filled()
        retryConfig.title = "Try again"
        retryConfig.baseBackgroundColor = Theme.rust
        retryConfig.baseForegroundColor = .white
        retryConfig.cornerStyle = .capsule
        retryConfig.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 28, bottom: 10, trailing: 28)
        retryButton.configuration = retryConfig

        // Filter button with the icon from Figma: a UIButton inside the bar button item.
        var filterConfig = UIButton.Configuration.plain()
        filterConfig.image = UIImage(systemName: "line.3.horizontal.decrease")
        filterConfig.imagePadding = 6
        filterConfig.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 13)
        filterConfig.baseForegroundColor = Theme.titleDark
        var filterTitle = AttributeContainer()
        filterTitle.font = Theme.text(15, weight: "Medium")
        filterConfig.attributedTitle = AttributedString("Filter", attributes: filterTitle)
        let filterButton = UIButton(configuration: filterConfig, primaryAction: UIAction { [weak self] _ in
            guard let self = self else { return }
            self.filterTapped(self.filterBarButton)
        })
        filterBarButton.customView = filterButton

        navigationController?.navigationBar.tintColor = .white
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
    }

    // MARK: - Actions

    @IBAction private func segmentChanged(_ sender: UISegmentedControl) {
        filterOptions.favoritesOnly = (sender.selectedSegmentIndex == 1)
        applyFilters()
    }

    @IBAction private func filterTapped(_ sender: UIBarButtonItem) {
        let storyboard = UIStoryboard(name: "FilterSort", bundle: nil)
        guard let filterController = storyboard.instantiateViewController(
            withIdentifier: "FilterSortViewController"
        ) as? FilterSortViewController else {
            return
        }
        filterController.options = filterOptions
        filterController.availablePlaceCount = friend.places.count
        filterController.places = friend.places
        filterController.onApply = { [weak self] selectedOptions in
            guard let self = self else { return }
            self.filterOptions = selectedOptions
            self.segmentedControl.selectedSegmentIndex = selectedOptions.favoritesOnly ? 1 : 0
            self.applyFilters()
        }
        present(filterController, animated: true)
    }

    @IBAction private func retryTapped() {
        loadPlaces()
    }
}

// MARK: - UITableViewDataSource

extension PlacesListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch screenState {
        case .loading: return skeletonRowCount
        case .loaded: return visiblePlaces.count
        case .empty, .error: return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: PlaceCell.reuseIdentifier,
            for: indexPath) as? PlaceCell else {
                return UITableViewCell()
            }

        switch screenState {
        case .loading:
            cell.showSkeleton()
        case .loaded:
            let place = visiblePlaces[indexPath.row]
            cell.configure(with: place)
            cell.onFavoriteTapped = { [weak self] in
                self?.toggleFavorite(place)
            }
        case .empty, .error:
            break
        }
        return cell
    }
}

// MARK: - UITableViewDelegate

extension PlacesListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard case .loaded = screenState else { return }
        let place = visiblePlaces[indexPath.row]

        let storyboard = UIStoryboard(name: "MemoryDetail", bundle: nil)
        guard let detailVC = storyboard.instantiateViewController(withIdentifier: "MemoryDetailViewController") as? MemoryDetailViewController else {
            return
        }
        detailVC.place = place
        detailVC.friendName = friend.name
        detailVC.onPlaceChanged = { [weak self] changedPlace in
            self?.replacePlace(changedPlace)
        }
        navigationController?.pushViewController(detailVC, animated: true)
    }
}
