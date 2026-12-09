//
//  MapViewController.swift
//  MemoryLand
//
//  Displays each friend's saved places as numbered map pins.
//

import MapKit
import UIKit

final class MapViewController: UIViewController {

    @IBOutlet private weak var mapView: MKMapView!
    @IBOutlet private weak var friendSegmentedControl: UISegmentedControl!

    private let friends = SampleData.friends
    private var selectedFriendIndex = 0

    private let unitedStatesRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.5, longitude: -98.35),
        span: MKCoordinateSpan(latitudeDelta: 27, longitudeDelta: 58)
    )

    override func viewDidLoad() {
        super.viewDidLoad()
        configureMap()
        configureFriendSelector()
        showPlaces(for: friends[selectedFriendIndex])
    }

    private func configureMap() {
        mapView.delegate = self
        mapView.mapType = .standard
        mapView.showsCompass = true
        mapView.showsScale = true
        mapView.setRegion(unitedStatesRegion, animated: false)

        navigationController?.navigationBar.tintColor = .white
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Theme.navy
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
        title = "Map"
    }

    private func configureFriendSelector() {
        friendSegmentedControl.removeAllSegments()
        for (index, friend) in friends.enumerated() {
            friendSegmentedControl.insertSegment(
                withTitle: friend.name,
                at: index,
                animated: false
            )
        }
        friendSegmentedControl.selectedSegmentIndex = selectedFriendIndex
        friendSegmentedControl.backgroundColor = Theme.rust
        friendSegmentedControl.selectedSegmentTintColor = .white
        friendSegmentedControl.setTitleTextAttributes(
            [.foregroundColor: UIColor.white, .font: Theme.text(14, weight: "Medium")],
            for: .normal
        )
        friendSegmentedControl.setTitleTextAttributes(
            [.foregroundColor: Theme.titleDark, .font: Theme.text(14, weight: "Medium")],
            for: .selected
        )
    }

    private func showPlaces(for friend: Friend) {
        let existingPlaceAnnotations = mapView.annotations.compactMap { $0 as? PlaceMapAnnotation }
        mapView.removeAnnotations(existingPlaceAnnotations)

        let newAnnotations = friend.places.enumerated().map { index, place in
            PlaceMapAnnotation(place: place, number: index + 1)
        }
        mapView.addAnnotations(newAnnotations)
        mapView.setRegion(unitedStatesRegion, animated: true)
    }

    @IBAction private func friendChanged(_ sender: UISegmentedControl) {
        guard friends.indices.contains(sender.selectedSegmentIndex) else { return }
        selectedFriendIndex = sender.selectedSegmentIndex
        showPlaces(for: friends[selectedFriendIndex])
    }
}

// MARK: - MKMapViewDelegate

extension MapViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard annotation is PlaceMapAnnotation else { return nil }

        let view = mapView.dequeueReusableAnnotationView(
            withIdentifier: NumberedMapAnnotationView.reuseIdentifier
        ) as? NumberedMapAnnotationView
            ?? NumberedMapAnnotationView(
                annotation: annotation,
                reuseIdentifier: NumberedMapAnnotationView.reuseIdentifier
            )

        view.annotation = annotation
        return view
    }
}
