//
//  MapViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

import MapKit
import UIKit

class MapViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var mapView: MKMapView!
    @IBOutlet private weak var friendSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var appTitleLabel: UILabel!
    @IBOutlet private weak var listButton: UIButton!

    // MARK: - Data

    private var friends = SampleData.friends
    private var currentFriend: Friend = SampleData.anara
    private var selectedPlace: Place?
    /// What was chosen in the Filter sheet; the map shows only matching pins.
    private var filterOptions = PlaceFilterOptions()
    /// The line of the trip and a timer that "draws" it little by little.
    private var routeRenderer: MKPolylineRenderer?
    private var routeTimer: Timer?
    private let placeCardView = PlaceMapCardView()

    /// The middle of the USA, zoomed out so all the states fit on screen.
    private let usaRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.5, longitude: -98.35),
        span: MKCoordinateSpan(latitudeDelta: 27, longitudeDelta: 58)
    )

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        mapView.delegate = self
        mapView.showsCompass = true
        mapView.showsScale = true
        mapView.setRegion(usaRegion, animated: false)

        setUpStyle()
        setUpPlaceCard()

        if let firstFriend = friends.first {
            currentFriend = firstFriend
            showPlaces(of: firstFriend)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        refreshFromStore()
        updateSegmentTitles()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func updateSegmentTitles() {
        for (index, friend) in friends.enumerated() where index < friendSegmentedControl.numberOfSegments {
            friendSegmentedControl.setTitle("● \(friend.name) · \(friend.places.count)", forSegmentAt: index)
        }
    }

    /// Memories can be edited on other screens (the list, the detail screen).
    /// Reads the saved version again so the card and the next screens show it.
    private func refreshFromStore() {
        friends = SampleData.friends
        guard let freshFriend = friends.first(where: { $0.name == currentFriend.name }) else { return }
        currentFriend = freshFriend
        if let selectedID = selectedPlace?.id,
           let freshPlace = freshFriend.places.first(where: { $0.id == selectedID }) {
            showCard(for: freshPlace)
        }
    }

    // MARK: - Map pins

    /// Removes the old pins and puts one numbered pin on every place of the friend.
    private func showPlaces(of friend: Friend) {
        currentFriend = friend
        selectedPlace = nil
        placeCardView.isHidden = true
        mapView.deselectAnnotation(mapView.selectedAnnotations.first, animated: false)
        mapView.removeAnnotations(mapView.annotations)

        // Filter sheet settings (newest first by default), the same order as the places list.
        let places = PlaceFiltering.apply(options: filterOptions, to: friend.places)
        for (index, place) in places.enumerated() {
            mapView.addAnnotation(PlaceMapAnnotation(place: place, number: index + 1))
        }
        showRoute(through: places)
        mapView.setRegion(usaRegion, animated: true)
    }

    // MARK: - Trip route

    /// Connects the places with one line in the order they were visited (oldest first).
    private func showRoute(through places: [Place]) {
        routeTimer?.invalidate()
        routeRenderer = nil
        mapView.removeOverlays(mapView.overlays)
        guard places.count > 1 else { return }

        let byDate = places.sorted { $0.visitDate < $1.visitDate }
        let coordinates = byDate.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
        let route = MKPolyline(coordinates: coordinates, count: coordinates.count)
        // .aboveRoads keeps the line under the pins
        mapView.addOverlay(route, level: .aboveRoads)
    }

    /// Makes the line a bit longer every 1/50 of a second until it is complete.
    @objc private func drawRouteStep() {
        guard let renderer = routeRenderer else {
            routeTimer?.invalidate()
            return
        }
        renderer.strokeEnd = min(1, renderer.strokeEnd + 0.025)
        renderer.setNeedsDisplay()
        if renderer.strokeEnd >= 1 {
            routeTimer?.invalidate()
        }
    }

    // MARK: - Place card

    private func setUpPlaceCard() {
        placeCardView.isHidden = true
        placeCardView.onOpen = { [weak self] in
            self?.openSelectedPlace()
        }
        view.addSubview(placeCardView)
        NSLayoutConstraint.activate([
            placeCardView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 26),
            placeCardView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -26),
            placeCardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18)
        ])
    }

    private func showCard(for place: Place) {
        // the pin keeps the place it was created with, so take the latest version of it
        let place = currentFriend.places.first(where: { $0.id == place.id }) ?? place
        selectedPlace = place
        placeCardView.configure(with: place)
        view.bringSubviewToFront(placeCardView)

        // the card slides up with a small bounce when it appears
        guard placeCardView.isHidden else { return }
        placeCardView.isHidden = false
        placeCardView.alpha = 0
        placeCardView.transform = CGAffineTransform(translationX: 0, y: 120)
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            self.placeCardView.alpha = 1
            self.placeCardView.transform = .identity
        }
    }

    private func hideCard() {
        selectedPlace = nil
        placeCardView.isHidden = true
    }

    // MARK: - Navigation

    private func openSelectedPlace() {
        guard let place = selectedPlace,
              let detailVC = UIStoryboard(name: "MemoryDetail", bundle: nil)
                .instantiateViewController(withIdentifier: "MemoryDetailViewController") as? MemoryDetailViewController else {
            return
        }

        detailVC.place = place
        detailVC.friendName = currentFriend.name
        detailVC.onPlaceChanged = { [weak self] updatedPlace in
            guard let self = self,
                  let index = self.currentFriend.places.firstIndex(where: { $0.id == updatedPlace.id }) else { return }
            self.currentFriend.places[index] = updatedPlace
            self.showCard(for: updatedPlace)
        }
        navigationController?.pushViewController(detailVC, animated: true)
    }

    /// The round button in the top right corner opens "Filter & sort" for the friend on the map.
    /// After Apply only the matching places stay on the map, numbered in the chosen order.
    @IBAction private func listTapped() {
        let storyboard = UIStoryboard(name: "FilterSort", bundle: nil)
        guard let filterController = storyboard.instantiateViewController(
            withIdentifier: "FilterSortViewController"
        ) as? FilterSortViewController else {
            return
        }
        filterController.options = filterOptions
        filterController.places = currentFriend.places
        filterController.availablePlaceCount = currentFriend.places.count
        filterController.onApply = { [weak self] selectedOptions in
            guard let self = self else { return }
            self.filterOptions = selectedOptions
            self.showPlaces(of: self.currentFriend)
        }
        present(filterController, animated: true)
    }

    // MARK: - Styling

    private func setUpStyle() {
        title = "Map"

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Theme.navy
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = .white

        styleAppTitle()
        styleListButton()

        // pale map like in Figma, so the rust pins stand out
        mapView.preferredConfiguration = MKStandardMapConfiguration(elevationStyle: .flat, emphasisStyle: .muted)
        mapView.layer.cornerRadius = 20
        mapView.layer.borderWidth = 3
        mapView.layer.borderColor = UIColor.white.cgColor

        let font = Theme.text(14, weight: "Medium")
        friendSegmentedControl.backgroundColor = Theme.lavender
        friendSegmentedControl.selectedSegmentTintColor = .white
        friendSegmentedControl.setTitleTextAttributes(
            [.foregroundColor: Theme.titleDark, .font: font], for: .normal
        )
        friendSegmentedControl.setTitleTextAttributes(
            [.foregroundColor: Theme.titleDark, .font: font], for: .selected
        )
    }

    /// "Memory Land" in white letters with a thick black outline and shadow, like in Figma.
    /// A text outline on this font shows lines inside the letters, so the outline is a second,
    /// black label behind the white one: the black letters drawn a bit fatter look like an outline.
    private func styleAppTitle() {
        let font = Theme.logo(28)
        let text = "Memory Land"

        appTitleLabel.attributedText = NSAttributedString(string: text, attributes: [
            .font: font,
            .foregroundColor: UIColor.white
        ])
        appTitleLabel.backgroundColor = .clear

        let shadow = NSShadow()
        shadow.shadowColor = UIColor.black
        shadow.shadowOffset = CGSize(width: 2, height: 3)
        shadow.shadowBlurRadius = 0

        let outlineLabel = UILabel()
        outlineLabel.attributedText = NSAttributedString(string: text, attributes: [
            .font: font,
            .foregroundColor: UIColor.black,
            .strokeColor: UIColor.black,
            // negative width = fill and outline, so the black letters just get fatter
            .strokeWidth: -14,
            .shadow: shadow
        ])
        outlineLabel.translatesAutoresizingMaskIntoConstraints = false
        view.insertSubview(outlineLabel, belowSubview: appTitleLabel)
        NSLayoutConstraint.activate([
            outlineLabel.centerXAnchor.constraint(equalTo: appTitleLabel.centerXAnchor),
            outlineLabel.centerYAnchor.constraint(equalTo: appTitleLabel.centerYAnchor)
        ])
    }

    /// Round white button with the list icon in the top right corner.
    private func styleListButton() {
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: "list.bullet")
        config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold)
        config.baseBackgroundColor = .white
        config.baseForegroundColor = UIColor(named: "MemoryBlue") ?? Theme.navy
        config.cornerStyle = .capsule
        listButton.configuration = config
        listButton.backgroundColor = .clear

        // the flag behind is white in this corner, so a soft shadow keeps the button visible
        listButton.layer.shadowColor = UIColor.black.cgColor
        listButton.layer.shadowOpacity = 0.25
        listButton.layer.shadowRadius = 4
        listButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        listButton.accessibilityLabel = "Filter places"
    }

    // MARK: - Actions

    /// Segment 0 is Anara, segment 1 is Louay (same order as SampleData.friends).
    @IBAction private func friendChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        guard index >= 0, index < friends.count else { return }
        Haptics.tap()
        showPlaces(of: friends[index])
    }
}

// MARK: - MKMapViewDelegate

extension MapViewController: MKMapViewDelegate {

    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard annotation is PlaceMapAnnotation else { return nil }

        let identifier = NumberedMapAnnotationView.reuseIdentifier
        if let pinView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? NumberedMapAnnotationView {
            pinView.annotation = annotation
            return pinView
        }
        return NumberedMapAnnotationView(annotation: annotation, reuseIdentifier: identifier)
    }

    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
        guard let annotation = view.annotation as? PlaceMapAnnotation else { return }
        Haptics.tap()
        showCard(for: annotation.place)
        // fly closer to the chosen place
        let region = MKCoordinateRegion(center: annotation.coordinate, latitudinalMeters: 900_000, longitudinalMeters: 900_000)
        mapView.setRegion(region, animated: true)
    }

    /// Draws the trip line in rust, starting empty so the timer can "draw" it.
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        guard let route = overlay as? MKPolyline else {
            return MKOverlayRenderer(overlay: overlay)
        }
        let renderer = MKPolylineRenderer(polyline: route)
        renderer.strokeColor = Theme.rust.withAlphaComponent(0.85)
        renderer.lineWidth = 3
        renderer.lineDashPattern = [8, 6]
        renderer.lineCap = .round
        renderer.strokeEnd = 0
        routeRenderer = renderer

        routeTimer?.invalidate()
        routeTimer = Timer.scheduledTimer(timeInterval: 0.02, target: self, selector: #selector(drawRouteStep), userInfo: nil, repeats: true)
        return renderer
    }

    func mapView(_ mapView: MKMapView, didDeselect view: MKAnnotationView) {
        // MapKit deselects the previous pin before selecting another one.
        // Keep the card visible if another place is already selected.
        guard mapView.selectedAnnotations.isEmpty else { return }
        hideCard()
        // tapped on the empty map: go back to the whole USA,
        // unless MapKit is just switching to another pin
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.mapView.selectedAnnotations.isEmpty else { return }
            self.mapView.setRegion(self.usaRegion, animated: true)
        }
    }
}
