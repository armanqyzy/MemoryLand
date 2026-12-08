//
//  FavoritesStore.swift
//  MemoryLand
//
//  Created by Anara Arman on 08.12.2026.
//

import Foundation

class FavoritesStore {

    static let shared = FavoritesStore()

    private var favoriteIDs: Set<UUID> = []

    private init() {
        for friend in SampleData.friends {
            for place in friend.places where place.isFavorite {
                favoriteIDs.insert(place.id)
            }
        }
    }

    func isFavorite(_ place: Place) -> Bool {
        return favoriteIDs.contains(place.id)
    }

    func toggle(_ place: Place) {
        if favoriteIDs.contains(place.id) {
            favoriteIDs.remove(place.id)
        } else {
            favoriteIDs.insert(place.id)
        }
    }
}
