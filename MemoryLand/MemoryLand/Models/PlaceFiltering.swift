//
//  PlaceFiltering.swift
//  MemoryLand
//
//  Created by Louay Ziani on 11.12.2026.
//
//  Applies the selected filters and sort order to a friend's saved places.
//

import Foundation

struct PlaceFiltering {

    static func apply(options: PlaceFilterOptions, to source: [Place]) -> [Place] {
        var places = source

        if options.favoritesOnly {
            places = places.filter { MemoryStore.shared.isFavorite($0) }
        }

        let stateQuery = options.state.trimmingCharacters(in: .whitespacesAndNewlines)
        if !stateQuery.isEmpty {
            places = places.filter { $0.location.localizedCaseInsensitiveContains(stateQuery) }
        }

        if !options.selectedCategories.isEmpty {
            places = places.filter { place in
                place.memories.contains { memory in
                    !Set(memory.categories).isDisjoint(with: options.selectedCategories)
                }
            }
        }

        switch options.sortOrder {
        case .newest:
            places.sort { $0.visitDate > $1.visitDate }
        case .aToZ:
            places.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .mostMemories:
            places.sort { $0.memories.count > $1.memories.count }
        }

        if options.maximumPlaces < places.count {
            places = Array(places.prefix(max(0, options.maximumPlaces)))
        }

        return places
    }
}
