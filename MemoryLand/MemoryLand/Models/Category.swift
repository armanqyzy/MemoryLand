//
//  Category.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

// tags a memory can have. raw value is the title shown on the chips in the UI
enum Category: String, CaseIterable, Hashable {
    case nature = "Nature"
    case city = "City"
    case food = "Food"
    case people = "People"
    case roadTrip = "Road trip"
    case education = "Education"
}

// MARK: - codable

// a String raw value is all that's needed to save a category
extension Category: Codable {}
