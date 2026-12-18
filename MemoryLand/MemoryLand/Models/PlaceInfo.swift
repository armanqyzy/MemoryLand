//
//  PlaceInfo.swift
//  MemoryLand
//
//  Created by Louay Ziani on 07.12.2026.
//

import Foundation

// what Wikipedia's REST "page summary" endpoint returns for one article
nonisolated struct PlaceInfo: Codable {
    let title: String
    // wikipedia's one-line summary, e.g. "Monument in New York City". not every article has one
    let shortDescription: String?
    // the plain-text intro paragraph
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

    // photo to show in lists. nil when the article has no picture
    var imageURL: URL? { thumbnail?.source }

    // the article itself, for "Read on Wikipedia"
    var pageURL: URL? { contentURLs?.desktop.page }

    // a sharper version of the photo for the detail screen
    var largeImageURL: URL? {
        guard let url = thumbnail?.source else { return nil }
        let fileName = url.lastPathComponent
        guard let sizeRange = fileName.range(of: #"^\d+px-"#, options: .regularExpression) else { return nil }
        let largeFileName = "960px-" + fileName[sizeRange.upperBound...]
        return url.deletingLastPathComponent().appendingPathComponent(largeFileName)
    }
}
