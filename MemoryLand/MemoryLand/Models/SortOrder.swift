//
//  SortOrder.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

/// Sort options from the "Filter & sort" sheet. Raw value is the segment title.
enum SortOrder: String, CaseIterable {
    case newest = "Newest"
    case aToZ = "A to Z"
    case mostMemories = "Most memories"
}
