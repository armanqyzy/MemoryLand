//
//  PlaceFilterOptions.swift
//  MemoryLand
//
//  Created by Louay Ziani on 11.12.2026.
//
//  Filter and sort settings returned by the filter sheet.
//

import Foundation

struct PlaceFilterOptions {
    var sortOrder: SortOrder = .newest
    var selectedCategories: Set<Category> = []
    var state: String = ""
    var favoritesOnly: Bool = false
    var maximumPlaces: Int = Int.max
}
