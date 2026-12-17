//
//  MemoryStore.swift
//  MemoryLand
//
//  Created by Louay Ziani on 13.12.2026.
//

import Foundation

/// Remembers what the user changes in the app, so it is still there after a restart:
/// - which places (and Discover attractions) are favorites
/// - memories that were edited on the detail screen
///
/// Everything is saved as one Codable value (JSON) in UserDefaults.
/// The sample data is never changed; saved edits are laid over it with `applyingEdits`.
final class MemoryStore {

    static let shared = MemoryStore()

    /// Everything the store keeps between launches.
    struct Snapshot {
        /// Keys of favorite places and attractions (see `Place.storageKey`).
        var favoriteKeys: Set<String>
        /// Edited memories. The key is "<place key>#<index of the memory in the place>".
        var editedMemories: [String: Memory]
        /// The whole list of memories of a place after one was added or deleted.
        /// The key is the place key. Optional, so data saved by older versions still loads.
        var savedMemories: [String: [Memory]]?
    }

    private static let defaultsKey = "MemoryLand.memoryStore"

    private let defaults: UserDefaults
    private var snapshot: Snapshot

    /// `defaults` can be swapped for a test suite; the app uses `MemoryStore.shared`.
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.snapshot = MemoryStore.load(from: defaults) ?? MemoryStore.firstLaunchSnapshot()
    }

    // MARK: - Loading and saving

    /// Nothing is saved yet (first launch), so start with the hearts from the sample data.
    private static func firstLaunchSnapshot() -> Snapshot {
        var favoriteKeys = Set<String>()
        for friend in SampleData.originalFriends {
            for place in friend.places where place.isFavorite {
                favoriteKeys.insert(place.storageKey)
            }
        }
        return Snapshot(favoriteKeys: favoriteKeys, editedMemories: [:], savedMemories: [:])
    }

    /// Nil when nothing was saved yet or the saved data can't be read.
    private static func load(from defaults: UserDefaults) -> Snapshot? {
        guard let data = defaults.data(forKey: defaultsKey) else { return nil }
        return try? JSONDecoder().decode(Snapshot.self, from: data)
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(snapshot)
            defaults.set(data, forKey: MemoryStore.defaultsKey)
        } catch {
            print("MemoryStore: couldn't save - \(error)")
        }
    }
}

// MARK: - Favorites

extension MemoryStore {

    func isFavorite(_ place: Place) -> Bool {
        snapshot.favoriteKeys.contains(place.storageKey)
    }

    func toggleFavorite(_ place: Place) {
        toggleFavorite(key: place.storageKey)
    }

    /// Discover attractions are favorited with the same store, under their own keys,
    /// so a heart on an attraction never changes a friend's place.
    func isFavorite(_ info: PlaceInfo) -> Bool {
        snapshot.favoriteKeys.contains(MemoryStore.favoriteKey(for: info))
    }

    func toggleFavorite(_ info: PlaceInfo) {
        toggleFavorite(key: MemoryStore.favoriteKey(for: info))
    }

    private func toggleFavorite(key: String) {
        if snapshot.favoriteKeys.contains(key) {
            snapshot.favoriteKeys.remove(key)
        } else {
            snapshot.favoriteKeys.insert(key)
        }
        save()
    }

    private static func favoriteKey(for info: PlaceInfo) -> String {
        "attraction:\(info.title)"
    }
}

// MARK: - Edited memories

extension MemoryStore {

    /// Saves the edited memory that is number `index` in `place.memories`.
    func saveEdit(_ memory: Memory, at index: Int, in place: Place) {
        snapshot.editedMemories[MemoryStore.editKey(for: place, at: index)] = memory
        save()
    }

    /// The place with its saved edits put in place of the original memories.
    /// Saves all memories of a place (after adding, editing or deleting one).
    func saveMemories(_ memories: [Memory], of place: Place) {
        var saved = snapshot.savedMemories ?? [:]
        saved[place.storageKey] = memories
        snapshot.savedMemories = saved
        save()
    }

    func applyingEdits(to place: Place) -> Place {
        var editedPlace = place
        // a full saved list wins over single edits
        if let memories = snapshot.savedMemories?[place.storageKey] {
            editedPlace.memories = memories
            return editedPlace
        }
        for index in editedPlace.memories.indices {
            if let memory = snapshot.editedMemories[MemoryStore.editKey(for: place, at: index)] {
                editedPlace.memories[index] = memory
            }
        }
        return editedPlace
    }

    func applyingEdits(to friend: Friend) -> Friend {
        var editedFriend = friend
        editedFriend.places = friend.places.map { applyingEdits(to: $0) }
        return editedFriend
    }

    private static func editKey(for place: Place, at index: Int) -> String {
        "\(place.storageKey)#\(index)"
    }
}

// MARK: - Codable

extension MemoryStore.Snapshot: Codable {}
