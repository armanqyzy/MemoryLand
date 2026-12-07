//
//  PlaceInfo.swift
//  MemoryLand
//
//  Created by Louay Ziani on 07.12.2026.
//

import Foundation

/// What Wikipedia's REST "page summary" endpoint returns for one article:
/// https://en.wikipedia.org/api/rest_v1/page/summary/{title}
/// Only the fields the app uses are decoded; everything else in the JSON is ignored.
nonisolated struct PlaceInfo: Codable {
    let title: String
    /// Wikipedia's one-line summary, e.g. "Monument in New York City". Not every article has one.
    let shortDescription: String?
    /// The plain-text intro paragraph.
    let extract: String
    let thumbnail: Thumbnail?
    let contentURLs: ContentURLs?

    nonisolated enum CodingKeys: String, CodingKey {
        case title
        case shortDescription = "description"
        case extract
        case thumbnail
        case contentURLs = "content_urls"
    }

    nonisolated struct Thumbnail: Codable {
        let source: URL
        let width: Int
        let height: Int
    }

    nonisolated struct ContentURLs: Codable {
        let desktop: Page

        nonisolated struct Page: Codable {
            let page: URL
        }
    }

    /// Photo to show in lists. Nil when the article has no picture.
    var imageURL: URL? { thumbnail?.source }

    /// The article itself, for "Read on Wikipedia".
    var pageURL: URL? { contentURLs?.desktop.page }
}
