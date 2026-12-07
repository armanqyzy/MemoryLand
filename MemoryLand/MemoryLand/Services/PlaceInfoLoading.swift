//
//  PlaceInfoLoading.swift
//  MemoryLand
//
//  Created by Louay Ziani on 07.12.2026.
//

import Foundation

/// Anything that can fetch Wikipedia info for a place.
/// View controllers only talk to this protocol, so they don't care whether the
/// data comes from the real API (`WikiService`) or canned data (`MockPlaceInfoService`).
///
/// Every completion closure is called on the main thread, so it is safe to touch UI in it.
nonisolated protocol PlaceInfoLoading {
    func loadInfo(for title: String, completion: @escaping (Result<PlaceInfo, Error>) -> Void)
}

nonisolated enum PlaceInfoError: Error, LocalizedError {
    case invalidURL
    case badStatus(Int)
    case emptyResponse
    case decoding
    case notFound(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Couldn't build the Wikipedia request."
        case .badStatus(let code): return "Wikipedia answered with status \(code)."
        case .emptyResponse: return "Wikipedia sent back nothing."
        case .decoding: return "Couldn't read the Wikipedia response."
        case .notFound(let title): return "No info for \(title)."
        }
    }
}

nonisolated extension PlaceInfoLoading {

    /// Loads several articles at once and keeps them in the order of `titles`.
    /// Articles that fail are skipped; it only fails if none of them loaded.
    /// Like `loadInfo`, it calls back on the main thread.
    func loadInfos(for titles: [String], completion: @escaping (Result<[PlaceInfo], Error>) -> Void) {
        guard !titles.isEmpty else {
            DispatchQueue.main.async { completion(.success([])) }
            return
        }

        var infos = [PlaceInfo?](repeating: nil, count: titles.count)
        var firstError: Error?
        var remaining = titles.count

        for (index, title) in titles.enumerated() {
            // loadInfo calls back on the main thread, so these callbacks never run at the same time.
            loadInfo(for: title) { result in
                switch result {
                case .success(let info):
                    infos[index] = info
                case .failure(let error):
                    if firstError == nil { firstError = error }
                }

                remaining -= 1
                guard remaining == 0 else { return }

                let loaded = infos.compactMap { $0 }
                if loaded.isEmpty, let error = firstError {
                    completion(.failure(error))
                } else {
                    completion(.success(loaded))
                }
            }
        }
    }
}
