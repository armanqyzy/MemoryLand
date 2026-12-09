//
//  PlaceMapAnnotation.swift
//  MemoryLand
//
//  Created by Louay Ziani on 09.12.2026.
//

import MapKit

/// One place on the map. MapKit reads coordinate, title and subtitle from here.
class PlaceMapAnnotation: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let title: String?
    let subtitle: String?
    /// The place itself, so the pin card can show it later.
    let place: Place
    /// The number shown inside the pin.
    let number: Int

    init(place: Place, number: Int) {
        coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
        title = place.name
        subtitle = place.location
        self.place = place
        self.number = number
        super.init()
    }
}
