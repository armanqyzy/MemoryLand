//
//  PlaceMapAnnotation.swift
//  MemoryLand
//
//  Represents one saved place on the friends map.
//

import MapKit

final class PlaceMapAnnotation: NSObject, MKAnnotation {
    dynamic var coordinate: CLLocationCoordinate2D
    let number: Int
    let placeName: String
    let placeLocation: String

    var title: String? { placeName }
    var subtitle: String? { placeLocation }

    init(place: Place, number: Int) {
        self.coordinate = CLLocationCoordinate2D(
            latitude: place.latitude,
            longitude: place.longitude
        )
        self.number = number
        self.placeName = place.name
        self.placeLocation = place.location
        super.init()
    }
}
