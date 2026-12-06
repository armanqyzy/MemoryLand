//
//  ScreenState.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

/// The four looks of the places list: skeleton rows, real rows,
/// "No favorites yet" and "Couldn't load place info".
enum ScreenState {
    case loading
    case loaded
    case empty
    case error
}
