//
//  MapViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

import MapKit
import UIKit

class MapViewController: UIViewController {

    // MARK: - outlets

    @IBOutlet private weak var mapView: MKMapView!
    @IBOutlet private weak var friendSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var appTitleLabel: UILabel!
    @IBOutlet private weak var listButton: UIButton!
    @IBOutlet private weak var appTitleOutlineLabel: UILabel!
    @IBOutlet private weak var placeCardView: PlaceMapCardView!

    // MARK: - data

    private var friends = SampleData.friends
    private var currentFriend: Friend = SampleData.anara
    private var selectedPlace: Place?
    // what was chosen in the Filter sheet; the map shows only matching pins
    private var filterOptions = PlaceFilterOptions()
    // draws the line of the trip between the pins
    private lazy var routeDrawer = TripRouteDrawer(mapView: mapView)

    // the middle of the USA, zoomed out so all the states fit on screen
    private let usaRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.5, longitude: -98.35),
        span: MKCoordinateSpan(latitudeDelta: 27, longitudeDelta: 58)
    )

    // MARK: - lifecycle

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

    // memories can be edited on other screens (the list, the detail screen)
    private func refreshFromStore() {
        friends = SampleData.friends
        guard let freshFriend = friends.first(where: { $0.name == currentFriend.name }) else { return }
        currentFriend = freshFriend
        if let selectedID = selectedPlace?.id,
           let freshPlace = freshFriend.places.first(where: { $0.id == selectedID }) {
            showCard(for: freshPlace)
        }
    }

    // MARK: - map pins

    // removes the old pins and puts one numbered pin on every place of the friend
    private func showPlaces(of friend: Friend) {
        currentFriend = friend
        selectedPlace = nil
        placeCardView.isHidden = true
        mapView.deselectAnnotation(mapView.selectedAnnotations.first, animated: false)
        mapView.removeAnnotations(mapView.annotations)

        // filter sheet settings (newest first by default), the same order as the places list
        let places = PlaceFiltering.apply(options: filterOptions, to: friend.places)
        for (index, place) in places.enumerated() {
            mapView.addAnnotation(PlaceMapAnnotation(place: place, number: index + 1))
        }
        routeDrawer.show(through: places)
        mapView.setRegion(usaRegion, animated: true)
    }

    // MARK: - place card

    private func setUpPlaceCard() {
        placeCardView.isHidden = true
        placeCardView.onOpen = { [weak self] in
            self?.openSelectedPlace()
        }
    }

    private func showCard(for place: Place) {
        // the pin keeps the place it was created with, so take the latest version of it
        let place = currentFriend.places.first(where: { $0.id == place.id }) ?? place
        selectedPlace = place
        placeCardView.configure(with: place)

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

    // MARK: - navigation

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

    // the round button in the top right corner opens "Filter & sort" for the friend on the map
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

    // MARK: - styling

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

    // "Memory Land": white label on top, fatter black label behind it as the outline
    private func styleAppTitle() {
        appTitleLabel.attributedText = Theme.logoText("Memory Land", size: 28)
        appTitleOutlineLabel.attributedText = Theme.logoOutlineText("Memory Land", size: 28)
    }

    // round white button with the list icon in the top right corner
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
        Theme.addSoftShadow(to: listButton, opacity: 0.25)
        listButton.accessibilityLabel = "Filter places"
    }

    // MARK: - actions

    // segment 0 is Anara, segment 1 is Louay (same order as SampleData.friends)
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

    // the trip line is drawn by TripRouteDrawer
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        routeDrawer.renderer(for: overlay)
    }

    func mapView(_ mapView: MKMapView, didDeselect view: MKAnnotationView) {
        // MapKit deselects the old pin before selecting a new one, so keep the card then
        guard mapView.selectedAnnotations.isEmpty else { return }
        hideCard()
        // tapped on the empty map: go back to the whole USA
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.mapView.selectedAnnotations.isEmpty else { return }
            self.mapView.setRegion(self.usaRegion, animated: true)
        }
    }
}
