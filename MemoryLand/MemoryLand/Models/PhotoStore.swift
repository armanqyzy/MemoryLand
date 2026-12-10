//
//  PhotoStore.swift
//  MemoryLand
//
//  Created by Anara Arman on 10.12.2026.
//

import Foundation
import UIKit

/// photos picked from the gallery are saved as .jpg files in the app's documents folder
/// memory keeps only the file name, the same way it keeps names of photos from assets
enum PhotoStore {

    /// saves the photo and returns its new file name, or nil if saving failed
    static func save(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        let name = "photo-\(UUID().uuidString).jpg"
        let url = URL.documentsDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url)
            return name
        } catch {
            return nil
        }
    }

    /// looks in assets first (our sample photos), then in documents (picked photos)
    static func image(named name: String) -> UIImage? {
        if let image = UIImage(named: name) {
            return image
        }
        let url = URL.documentsDirectory.appendingPathComponent(name)
        return UIImage(contentsOfFile: url.path)
    }
}
