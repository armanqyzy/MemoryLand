//
//  Place.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

// a place in the USA that a friend visited, with the memories they kept there
struct Place {
    let id = UUID()
    let name: String
    // what the card shows under the name, e.g. "Arizona" or "Hope, Arkansas"
    let location: String
    // used later to ask the Wikipedia REST API for the description
    let wikipediaTitle: String
    let latitude: Double
    let longitude: Double
    // month and year shown on the card; also what "Newest" sorts by
    let visitDate: Date
    // image name in Assets.xcassets for the card thumbnail
    let coverPhotoName: String
    var isFavorite: Bool
    var memories: [Memory]

    // name used to save things about this place
    var storageKey: String {
        "place:\(wikipediaTitle)"
    }

    // "3 memories" / "1 memory" for the pill on the card
    var memoriesText: String {
        memories.count == 1 ? "1 memory" : "\(memories.count) memories"
    }
}
