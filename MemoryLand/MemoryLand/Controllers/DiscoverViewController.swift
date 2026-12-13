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

    private var attractions: [PlaceInfo] = []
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
        setUpMapButton()
        tableView.dataSource = self
        tableView.delegate = self
        loadAttractions()
    }

    // MARK: - Loading

    private func loadAttractions() {
        requestID = UUID()
        let currentRequestID = requestID
        attractions = []
        screenState = .loading

        // The service calls back on the main thread, so the UI can be updated right here.
        service.loadInfos(for: Attractions.wikipediaTitles) { [weak self] result in
            guard let self = self, self.requestID == currentRequestID else { return }
            switch result {
            case .success(let infos):
                self.attractions = infos
                self.screenState = infos.isEmpty ? .empty : .loaded
            case .failure:
                self.attractions = []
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
            showStateMessage(icon: "mappin.slash",
                             title: "Nothing to show yet",
                             message: "Wikipedia didn't send back any attractions.",
                             canRetry: true)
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
        titleLabel.font = Theme.title(24)
        titleLabel.textColor = .white
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.6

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

    /// "Map →" button in the top right corner that goes back to the main map.
    private func setUpMapButton() {
        var config = UIButton.Configuration.plain()
        config.title = "Map"
        config.image = UIImage(systemName: "arrow.right")
        config.imagePlacement = .trailing
        config.imagePadding = 6
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 8, bottom: 6, trailing: 8)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = Theme.text(16, weight: "Medium")
            return outgoing
        }

        let button = UIButton(configuration: config)
        button.addTarget(self, action: #selector(mapTapped), for: .touchUpInside)
        button.accessibilityLabel = "Map"
        button.accessibilityHint = "Go back to the main map"
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: button)
    }

    // MARK: - Actions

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
