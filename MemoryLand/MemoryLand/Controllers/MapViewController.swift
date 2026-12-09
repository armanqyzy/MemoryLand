//
//  MapViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

import MapKit
import UIKit

class MapViewController: UIViewController {

// Outlets
    @IBOutlet private weak var mapView: MKMapView!
    @IBOutlet private weak var friendSegmentedControl: UISegmentedControl!

// Data
    private let friends = SampleData.friends

    /// The middle of the USA, zoomed out so all the states fit on screen.
    private let usaRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.5, longitude: -98.35),
        span: MKCoordinateSpan(latitudeDelta: 27, longitudeDelta: 58)
    )

// Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        mapView.delegate = self
        mapView.showsCompass = true
        mapView.showsScale = true
        mapView.setRegion(usaRegion, animated: false)

        setUpStyle()
        if let firstFriend = friends.first {
            showPlaces(of: firstFriend)
        }
    }

// Showing pins
    /// Removes the old pins and puts one numbered pin on every place of the friend.
    private func showPlaces(of friend: Friend) {
        mapView.removeAnnotations(mapView.annotations)

        // newest first, like the places list, so pin 1 is the first row there
        let places = friend.places.sorted { $0.visitDate > $1.visitDate }
        var number = 1
        for place in places {
            let pin = PlaceMapAnnotation(place: place, number: number)
            mapView.addAnnotation(pin)
            number += 1
        }
        mapView.setRegion(usaRegion, animated: true)
    }

// Styling
    private func setUpStyle() {
        title = "Map"

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Theme.navy
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = .white

        let font = Theme.text(14, weight: "Medium")
        friendSegmentedControl.backgroundColor = Theme.rust
        friendSegmentedControl.selectedSegmentTintColor = .white
        friendSegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: font], for: .normal)
        friendSegmentedControl.setTitleTextAttributes([.foregroundColor: Theme.titleDark, .font: font], for: .selected)
    }

// Actions
    /// Segment 0 is Anara, segment 1 is Louay (same order as SampleData.friends).
    @IBAction private func friendChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        guard index >= 0, index < friends.count else { return }
        showPlaces(of: friends[index])
    }
}

// Map view
extension MapViewController: MKMapViewDelegate {

    /// Gives every place our own pin instead of the default red one.
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard annotation is PlaceMapAnnotation else { return nil }

        let identifier = NumberedMapAnnotationView.reuseIdentifier
        if let pinView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? NumberedMapAnnotationView {
            pinView.annotation = annotation
            return pinView
        }
        return NumberedMapAnnotationView(annotation: annotation, reuseIdentifier: identifier)
    }
}
