//
//  Memory.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

/// One story a friend saved about a place: a title, a note, a date and photos.
struct Memory {
    let id = UUID()
    let title: String
    let note: String
    let date: Date
    let categories: [Category]
    /// Names of images in Assets.xcassets.
    let photoNames: [String]
}

// MARK: - Codable

extension Memory: Codable {

    /// `id` is left out on purpose: it is created again every time a memory is loaded.
    enum CodingKeys: String, CodingKey {
        case title
        case note
        case date
        case categories
        case photoNames
    }
}
