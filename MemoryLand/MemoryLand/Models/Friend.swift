//
//  Friend.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

/// One of the two travellers on the map.
struct Friend {
    let id = UUID()
    let name: String
    /// Small label on the Friends tab, e.g. "Work and Travel".
    let tagline: String
    var places: [Place]
}
