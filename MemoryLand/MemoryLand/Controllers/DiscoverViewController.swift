//
//  DiscoverViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

import UIKit

/// Discover tab: "Main Tourist Attractions", loaded from Wikipedia.
class DiscoverViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var tableView: UITableView!

    @IBOutlet private weak var stateView: UIView!
    @IBOutlet private weak var stateIconContainer: UIView!
    @IBOutlet private weak var stateIconView: UIImageView!
    @IBOutlet private weak var stateTitleLabel: UILabel!
    @IBOutlet private weak var stateMessageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Data

    /// Real Wikipedia by default. Swap in `MockPlaceInfoService()` to work offline.
    var service: any PlaceInfoLoading = WikiService()

    /// What is shown in the table (in the chosen order).
    private var attractions: [PlaceInfo] = []
    /// The same places in the order Wikipedia sent them, so "Default order" can bring it back.
    private var loadedAttractions: [PlaceInfo] = []
    /// What was chosen in the Filter sheet.
    private var filterOptions = PlaceFilterOptions()
    private var filterButton: UIButton?
    /// Pull the list down to load everything from Wikipedia again.
    private let refreshControl = UIRefreshControl()
    private let skeletonRowCount = 4
    /// Ignore callbacks from an earlier request if the user retries before it finishes.
    private var requestID = UUID()

    private var screenState: ScreenState = .loading {
        didSet { render() }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setUpStyle()
        setUpBarButtons()
        tableView.dataSource = self
        tableView.delegate = self
        refreshControl.tintColor = .white
        refreshControl.addTarget(self, action: #selector(pulledToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
        loadAttractions()
    }

    // MARK: - Loading

    private func loadAttractions() {
        requestID = UUID()
        let currentRequestID = requestID
        attractions = []
        loadedAttractions = []
        screenState = .loading

        // The service calls back on the main thread, so the UI can be updated right here.
        service.loadInfos(for: Attractions.wikipediaTitles) { [weak self] result in
            guard let self = self, self.requestID == currentRequestID else { return }
            self.refreshControl.endRefreshing()
            switch result {
            case .success(let infos):
                self.loadedAttractions = infos
                self.applyFilters()
            case .failure:
                self.attractions = []
                self.loadedAttractions = []
                self.screenState = .error
            }
        }
    }

    // MARK: - Rendering

    private func render() {
        titleLabel.text = "Main Tourist Attractions"

        var showsList = false

        switch screenState {
        case .loading:
            showsList = true
            loadingIndicator.startAnimating()
            loadingIndicator.isHidden = false
            subtitleLabel.text = "Loading places from Wikipedia…"
        case .loaded:
            showsList = true
            loadingIndicator.stopAnimating()
            subtitleLabel.text = "\(attractions.count) places · descriptions from Wikipedia"
        case .empty:
            loadingIndicator.stopAnimating()
            subtitleLabel.text = "Descriptions from Wikipedia"
            if loadedAttractions.isEmpty {
                showStateMessage(icon: "mappin.slash",
                                 title: "Nothing to show yet",
                                 message: "Wikipedia didn't send back any attractions.",
                                 canRetry: true)
            } else {
                showStateMessage(icon: "line.3.horizontal.decrease.circle",
                                 title: "No matching places",
                                 message: "Try changing or resetting your filters.",
                                 canRetry: false)
            }
        case .error:
            loadingIndicator.stopAnimating()
            subtitleLabel.text = "Descriptions from Wikipedia"
            showStateMessage(icon: "wifi.slash",
                             title: "Couldn't load place info",
                             message: "Check your connection and try again.",
                             canRetry: true)
        }

        tableView.isHidden = !showsList
        stateView.isHidden = showsList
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
        titleLabel.font = Theme.text(26, weight: "Bold")
        titleLabel.textColor = .white
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.6

        // the flag behind the header is white in places, a soft shadow keeps white text readable
        addTextShadow(to: titleLabel)
        addTextShadow(to: subtitleLabel)

        subtitleLabel.font = Theme.text(13)
        subtitleLabel.textColor = .white
        loadingIndicator.color = .white
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.accessibilityLabel = "Loading places"

        tableView.backgroundColor = .clear
        tableView.showsVerticalScrollIndicator = false
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 150

        stateIconContainer.backgroundColor = UIColor(named: "TagBackground") ?? Theme.lavender
        stateIconContainer.layer.cornerRadius = 36
        stateIconView.tintColor = Theme.favoritesRed
        stateIconView.contentMode = .scaleAspectFit

        stateTitleLabel.font = Theme.text(18, weight: "Bold")
        stateTitleLabel.textColor = .white
        stateMessageLabel.font = Theme.text(14)
        stateMessageLabel.textColor = Theme.lavender
        stateMessageLabel.numberOfLines = 0
        stateTitleLabel.textAlignment = .center
        stateMessageLabel.textAlignment = .center
        stateView.isHidden = true

        var retryConfig = UIButton.Configuration.filled()
        retryConfig.title = "Try again"
        retryConfig.baseBackgroundColor = Theme.rust
        retryConfig.baseForegroundColor = .white
        retryConfig.cornerStyle = .capsule
        retryConfig.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 28, bottom: 10, trailing: 28)
        retryButton.configuration = retryConfig
        retryButton.accessibilityHint = "Reload attraction information"

        navigationController?.navigationBar.tintColor = .white
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
    }

    /// "‹ Map" on the left (goes back to the map) and a white "Filter" pill on the right, like in Figma.
    private func setUpBarButtons() {
        var mapConfig = UIButton.Configuration.plain()
        mapConfig.title = "Map"
        mapConfig.image = UIImage(systemName: "chevron.left")
        mapConfig.imagePadding = 6
        mapConfig.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        mapConfig.baseForegroundColor = .white
        mapConfig.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 8)
        mapConfig.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = Theme.text(16, weight: "Medium")
            return outgoing
        }
        let mapButton = UIButton(configuration: mapConfig)
        mapButton.addTarget(self, action: #selector(mapTapped), for: .touchUpInside)
        mapButton.accessibilityLabel = "Back to map"
        addTextShadow(to: mapButton)
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: mapButton)

        var filterConfig = UIButton.Configuration.filled()
        filterConfig.title = "Filter"
        filterConfig.baseBackgroundColor = .white
        filterConfig.baseForegroundColor = Theme.titleDark
        filterConfig.cornerStyle = .capsule
        filterConfig.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16)
        filterConfig.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = Theme.text(14, weight: "Medium")
            return outgoing
        }
        let button = UIButton(configuration: filterConfig)
        button.addTarget(self, action: #selector(filterTapped), for: .touchUpInside)
        filterButton = button
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: button)
    }

    /// Small dark shadow under white text, so it can be read on the white parts of the flag.
    private func addTextShadow(to view: UIView) {
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.45
        view.layer.shadowRadius = 3
        view.layer.shadowOffset = CGSize(width: 0, height: 1)
    }

    // MARK: - Filtering

    private func applyFilters() {
        attractions = AttractionFiltering.apply(options: filterOptions, to: loadedAttractions)
        screenState = attractions.isEmpty ? .empty : .loaded
    }

    /// Opens the same "Filter & sort" sheet as the places list, set up for attractions.
    @objc private func filterTapped() {
        guard !loadedAttractions.isEmpty else { return }
        let storyboard = UIStoryboard(name: "FilterSort", bundle: nil)
        guard let filterController = storyboard.instantiateViewController(
            withIdentifier: "FilterSortViewController"
        ) as? FilterSortViewController else {
            return
        }
        filterController.options = filterOptions
        filterController.attractions = loadedAttractions
        filterController.availablePlaceCount = loadedAttractions.count
        filterController.onApply = { [weak self] selectedOptions in
            self?.filterOptions = selectedOptions
            self?.applyFilters()
        }
        present(filterController, animated: true)
    }

    // MARK: - Actions

    @objc private func pulledToRefresh() {
        Haptics.tap()
        loadAttractions()
    }

    @IBAction private func retryTapped() {
        loadAttractions()
    }

    /// Switches to the Map tab and makes sure it shows the main map (not a pushed screen).
    @objc private func mapTapped() {
        guard let tabBarController = tabBarController else { return }

        let mapIndex = tabBarController.viewControllers?.firstIndex { controller in
            if let nav = controller as? UINavigationController {
                return nav.viewControllers.first is MapViewController
            }
            return controller is MapViewController
        } ?? 0

        if let mapNav = tabBarController.viewControllers?[mapIndex] as? UINavigationController {
            mapNav.popToRootViewController(animated: false)
        }
        tabBarController.selectedIndex = mapIndex
    }
}

// MARK: - UITableViewDataSource

extension DiscoverViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch screenState {
        case .loading: return skeletonRowCount
        case .loaded: return attractions.count
        case .empty, .error: return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: AttractionCell.reuseIdentifier,
                                                       for: indexPath) as? AttractionCell else {
            return UITableViewCell()
        }

        switch screenState {
        case .loading:
            cell.showSkeleton()
        case .loaded:
            cell.configure(with: attractions[indexPath.row])
        case .empty, .error:
            break
        }
        return cell
    }
}

// MARK: - UITableViewDelegate

extension DiscoverViewController: UITableViewDelegate {

    /// Tap a row to open its detail screen. The info we already loaded is passed forward,
    /// so the detail screen doesn't have to ask Wikipedia again.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard case .loaded = screenState else { return }

        let storyboard = UIStoryboard(name: "AttractionDetail", bundle: nil)
        guard let detailVC = storyboard.instantiateViewController(
            withIdentifier: "AttractionDetailViewController"
        ) as? AttractionDetailViewController else {
            assertionFailure("AttractionDetailViewController storyboard scene is missing its identifier.")
            return
        }
        detailVC.info = attractions[indexPath.row]
        navigationController?.pushViewController(detailVC, animated: true)
    }
}
