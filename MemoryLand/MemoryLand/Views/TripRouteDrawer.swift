//
//  TripRouteDrawer.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import MapKit

// draws the trip line between the places (oldest first) and animates it.
// it is a class (NSObject) because the Timer needs an object to call drawStep on
class TripRouteDrawer: NSObject {

    private weak var mapView: MKMapView?
    private var renderer: MKPolylineRenderer?
    private var timer: Timer?

    init(mapView: MKMapView) {
        self.mapView = mapView
    }

    // removes the old line and adds a new one through the places
    func show(through places: [Place]) {
        timer?.invalidate()
        renderer = nil
        guard let mapView = mapView else { return }
        mapView.removeOverlays(mapView.overlays)
        guard places.count > 1 else { return }

        let byDate = places.sorted { $0.visitDate < $1.visitDate }
        let coordinates = byDate.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
        let route = MKPolyline(coordinates: coordinates, count: coordinates.count)
        // .aboveRoads keeps the line under the pins
        mapView.addOverlay(route, level: .aboveRoads)
    }

    // called from the map delegate: a rust dashed line that starts empty
    func renderer(for overlay: MKOverlay) -> MKOverlayRenderer {
        guard let route = overlay as? MKPolyline else {
            return MKOverlayRenderer(overlay: overlay)
        }
        let newRenderer = MKPolylineRenderer(polyline: route)
        newRenderer.strokeColor = Theme.rust.withAlphaComponent(0.85)
        newRenderer.lineWidth = 3
        newRenderer.lineDashPattern = [8, 6]
        newRenderer.lineCap = .round
        newRenderer.strokeEnd = 0
        renderer = newRenderer

        timer?.invalidate()
        timer = Timer.scheduledTimer(timeInterval: 0.02, target: self, selector: #selector(drawStep), userInfo: nil, repeats: true)
        return newRenderer
    }

    // makes the line a bit longer every 1/50 of a second until it is complete
    @objc private func drawStep() {
        guard let renderer = renderer else {
            timer?.invalidate()
            return
        }
        renderer.strokeEnd = min(1, renderer.strokeEnd + 0.025)
        renderer.setNeedsDisplay()
        if renderer.strokeEnd >= 1 {
            timer?.invalidate()
        }
    }
}
