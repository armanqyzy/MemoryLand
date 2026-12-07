//
//  WikiService.swift
//  MemoryLand
//
//  Created by Louay Ziani on 07.12.2026.
//

import Foundation

/// Talks to the Wikipedia REST API with URLSession and decodes the JSON into `PlaceInfo`.
nonisolated final class WikiService: PlaceInfoLoading {

    private let session: URLSession
    private let summaryURL = "https://en.wikipedia.org/api/rest_v1/page/summary/"

    init(session: URLSession = .shared) {
        self.session = session
    }

    func loadInfo(for title: String, completion: @escaping (Result<PlaceInfo, Error>) -> Void) {
        guard let encodedTitle = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: summaryURL + encodedTitle) else {
            deliver(.failure(PlaceInfoError.invalidURL), to: completion)
            return
        }

        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        // Wikimedia asks API clients to send a descriptive User-Agent.
        request.setValue("MemoryLand/1.0 (KBTU student project)", forHTTPHeaderField: "User-Agent")

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                DispatchQueue.main.async { completion(.failure(PlaceInfoError.badStatus(http.statusCode))) }
                return
            }
            guard let data = data, !data.isEmpty else {
                DispatchQueue.main.async { completion(.failure(PlaceInfoError.emptyResponse)) }
                return
            }

            let result: Result<PlaceInfo, Error>
            do {
                result = .success(try JSONDecoder().decode(PlaceInfo.self, from: data))
            } catch {
                result = .failure(PlaceInfoError.decoding)
            }
            DispatchQueue.main.async { completion(result) }
        }
        task.resume()
    }

    /// Makes sure the closure always runs on the main thread, even for errors found before any request.
    private func deliver(_ result: Result<PlaceInfo, Error>, to completion: @escaping (Result<PlaceInfo, Error>) -> Void) {
        DispatchQueue.main.async { completion(result) }
    }
}
