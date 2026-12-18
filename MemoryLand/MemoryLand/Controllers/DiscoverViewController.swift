//
//  DiscoverViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

import UIKit

// discover tab: "Main Tourist Attractions", loaded from Wikipedia
class DiscoverViewController: UIViewController {

    // MARK: - outlets

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var tableView: UITableView!

    // the empty / error message, its labels and Try again button are inside it
    @IBOutlet private weak var stateView: StateMessageView!

    // MARK: - data

    // real Wikipedia by default. swap in `MockPlaceInfoService()` to work offline
    var service: any PlaceInfoLoading = WikiService()

    // what is shown in the table (in the chosen order)
    private var attractions: [PlaceInfo] = []
    // the same places in the order Wikipedia sent them, so "Default order" can bring it back
    private var loadedAttractions: [PlaceInfo] = []
    // what was chosen in the Filter sheet
    private var filterOptions = PlaceFilterOptions()
    // pull the list down to load everything from Wikipedia again
    private let refreshControl = UIRefreshControl()
    private let skeletonRowCount = 4
    // ignore callbacks from an earlier request if the user retries before it finishes
    private var requestID = UUID()

    private var screenState: ScreenState = .loading {
        didSet { render() }
    }

    // MARK: - lifecycle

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

    // MARK: - loading

    private func loadAttractions() {
        requestID = UUID()
        let currentRequestID = requestID
        attractions = []
        loadedAttractions = []
        screenState = .loading

        // the service calls back on the main thread, so the UI can be updated right here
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

    // MARK: - rendering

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
                stateView.show(icon: "mappin.slash",
                               title: "Nothing to show yet",
                               message: "Wikipedia didn't send back any attractions.",
                               canRetry: true)
            } else {
                stateView.show(icon: "line.3.horizontal.decrease.circle",
                               title: "No matching places",
                               message: "Try changing or resetting your filters.",
                               canRetry: false)
            }
        case .error:
            loadingIndicator.stopAnimating()
            subtitleLabel.text = "Descriptions from Wikipedia"
            stateView.show(icon: "wifi.slash",
                           title: "Couldn't load place info",
                           message: "Check your connection and try again.",
                           canRetry: true)
        }

        tableView.isHidden = !showsList
        stateView.isHidden = showsList
        tableView.reloadData()
    }

    // MARK: - styling

    private func setUpStyle() {
        titleLabel.font = Theme.text(26, weight: "Bold")
        titleLabel.textColor = .white
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.6

        // the flag behind the header is white in places, a soft shadow keeps white text readable
        Theme.addSoftShadow(to: titleLabel)
        Theme.addSoftShadow(to: subtitleLabel)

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

        stateView.isHidden = true

        navigationController?.navigationBar.tintColor = .white
        Theme.makeTransparent(navigationItem)
    }

    // "‹ Map" on the left (goes back to the map) and a white "Filter" pill on the right
    private func setUpBarButtons() {
        navigationItem.leftBarButtonItem = NavigationButtons.back(title: "Map", target: self, action: #selector(mapTapped))
        navigationItem.rightBarButtonItem = NavigationButtons.filterPill(target: self, action: #selector(filterTapped))
    }

    // MARK: - filtering

    private func applyFilters() {
        attractions = AttractionFiltering.apply(options: filterOptions, to: loadedAttractions)
        screenState = attractions.isEmpty ? .empty : .loaded
    }

    // opens the same "Filter & sort" sheet as the places list, set up for attractions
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

    // MARK: - actions

    @objc private func pulledToRefresh() {
        Haptics.tap()
        loadAttractions()
    }

    @IBAction private func retryTapped() {
        loadAttractions()
    }

    // switches to the Map tab and makes sure it shows the main map (not a pushed screen)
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

    // tap a row to open its detail screen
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
