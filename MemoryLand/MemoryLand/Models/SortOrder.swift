//
//  SortOrder.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

// sort options from the "Filter & sort" sheet. raw value is the segment title
enum SortOrder: String, CaseIterable {
    case newest = "Newest"
    case aToZ = "A to Z"
    case mostMemories = "Most memories"
}
