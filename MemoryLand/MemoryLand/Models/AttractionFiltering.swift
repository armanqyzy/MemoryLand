//
//  AttractionFiltering.swift
//  MemoryLand
//
//  Created by Anara Arman on 17.12.2026.
//

import Foundation

/// Applies the Filter sheet settings to the Discover attractions from Wikipedia.
/// Attractions have no categories, so only sort, state text and favorites are used.
struct AttractionFiltering {

    static func apply(options: PlaceFilterOptions, to source: [PlaceInfo]) -> [PlaceInfo] {
        var attractions = source

        if options.favoritesOnly {
            attractions = attractions.filter { MemoryStore.shared.isFavorite($0) }
        }

        // Wikipedia's text says where the place is, e.g. "national park in Arizona"
        let stateQuery = options.state.trimmingCharacters(in: .whitespacesAndNewlines)
        if !stateQuery.isEmpty {
            attractions = attractions.filter { info in
                info.title.localizedCaseInsensitiveContains(stateQuery)
                    || (info.shortDescription ?? "").localizedCaseInsensitiveContains(stateQuery)
                    || info.extract.localizedCaseInsensitiveContains(stateQuery)
            }
        }

        // "Default" keeps Wikipedia's order
        if options.sortOrder == .aToZ {
            attractions.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }

        return attractions
    }
}
