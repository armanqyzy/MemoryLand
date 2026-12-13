//
//  Place.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

/// A place in the USA that a friend visited, with the memories they kept there.
struct Place {
    let id = UUID()
    let name: String
    /// What the card shows under the name, e.g. "Arizona" or "Hope, Arkansas".
    let location: String
    /// Used later to ask the Wikipedia REST API for the description.
    let wikipediaTitle: String
    let latitude: Double
    let longitude: Double
    /// Month and year shown on the card; also what "Newest" sorts by.
    let visitDate: Date
    /// Image name in Assets.xcassets for the card thumbnail.
    let coverPhotoName: String
    var isFavorite: Bool
    var memories: [Memory]

    /// Name used to save things about this place. `id` is new on every launch,
    /// the Wikipedia title stays the same, so it is what the store uses.
    var storageKey: String {
        "place:\(wikipediaTitle)"
    }

    /// "3 memories" / "1 memory" for the pill on the card.
    var memoriesText: String {
        memories.count == 1 ? "1 memory" : "\(memories.count) memories"
    }
}
