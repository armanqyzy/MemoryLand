//
//  MockPlaceInfoService.swift
//  MemoryLand
//
//  Created by Louay Ziani on 07.12.2026.
//

import Foundation

/// Fake `PlaceInfoLoading` with canned data: works offline, never hits Wikipedia.
/// Use it for demos, previews and tests, e.g. `DiscoverViewController.service = MockPlaceInfoService()`.
/// Set `shouldFail` to see the "Couldn't load place info" state.
nonisolated final class MockPlaceInfoService: PlaceInfoLoading {

    private let delay: TimeInterval
    private let shouldFail: Bool

    init(delay: TimeInterval = 0.8, shouldFail: Bool = false) {
        self.delay = delay
        self.shouldFail = shouldFail
    }

    func loadInfo(for title: String, completion: @escaping (Result<PlaceInfo, Error>) -> Void) {
        let result: Result<PlaceInfo, Error>
        if shouldFail {
            result = .failure(PlaceInfoError.badStatus(500))
        } else if let info = MockPlaceInfoService.infos[title] {
            result = .success(info)
        } else {
            result = .failure(PlaceInfoError.notFound(title))
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            completion(result)
        }
    }

    // MARK: - Canned data (no photos, so the cells show their placeholder)

    private static func make(_ title: String, _ shortDescription: String, _ extract: String, page: String) -> PlaceInfo {
        PlaceInfo(
            title: title,
            shortDescription: shortDescription,
            extract: extract,
            thumbnail: nil,
            contentURLs: URL(string: "https://en.wikipedia.org/wiki/\(page)").map {
                PlaceInfo.ContentURLs(desktop: PlaceInfo.ContentURLs.Page(page: $0))
            }
        )
    }

    private static let infos: [String: PlaceInfo] = [
        "Statue_of_Liberty": make(
            "Statue of Liberty", "Monument in New York City",
            "A huge copper statue on Liberty Island in New York Harbor, given to the United States by France and opened in 1886.",
            page: "Statue_of_Liberty"),
        "Grand_Canyon_National_Park": make(
            "Grand Canyon National Park", "National park in Arizona",
            "A national park in Arizona built around a steep-sided canyon carved by the Colorado River.",
            page: "Grand_Canyon_National_Park"),
        "Golden_Gate_Bridge": make(
            "Golden Gate Bridge", "Suspension bridge in San Francisco",
            "A red-orange suspension bridge that crosses the strait between San Francisco Bay and the Pacific Ocean.",
            page: "Golden_Gate_Bridge"),
        "Yellowstone_National_Park": make(
            "Yellowstone National Park", "National park in the United States",
            "The first national park in the world, known for geysers, hot springs and wildlife across Wyoming, Montana and Idaho.",
            page: "Yellowstone_National_Park"),
        "Mount_Rushmore": make(
            "Mount Rushmore", "Sculpture in South Dakota",
            "A mountain in the Black Hills of South Dakota with the faces of four presidents carved into the granite.",
            page: "Mount_Rushmore"),
        "Niagara_Falls": make(
            "Niagara Falls", "Group of waterfalls on the US-Canada border",
            "Three waterfalls on the Niagara River at the border between New York and Ontario, among the most powerful in North America.",
            page: "Niagara_Falls"),
        "Times_Square": make(
            "Times Square", "Commercial intersection in Manhattan",
            "A busy intersection in Midtown Manhattan famous for its bright billboards, theatres and New Year's Eve crowds.",
            page: "Times_Square"),
        "Lincoln_Memorial": make(
            "Lincoln Memorial", "Memorial in Washington, D.C.",
            "A memorial on the National Mall in Washington, D.C., built to honor Abraham Lincoln, with a large seated statue inside.",
            page: "Lincoln_Memorial"),
        "Yosemite_National_Park": make(
            "Yosemite National Park", "National park in California",
            "A national park in California's Sierra Nevada, known for granite cliffs, waterfalls and giant sequoia groves.",
            page: "Yosemite_National_Park"),
        "Las_Vegas_Strip": make(
            "Las Vegas Strip", "Street in Nevada",
            "A stretch of Las Vegas Boulevard lined with large casino resorts, shows and neon lights.",
            page: "Las_Vegas_Strip")
    ]
}
