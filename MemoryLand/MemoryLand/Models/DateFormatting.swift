//
//  DateFormatting.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import Foundation

// the two date formats of the app, written once and used on every screen
extension Date {

    private static let monthYearFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "LLLL yyyy"
        return formatter
    }()

    private static let fullFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()

    // "September 2026", on cards and in lists
    var monthYearText: String {
        Date.monthYearFormatter.string(from: self)
    }

    // "September 3, 2026", on the memory screen and in the edit form
    var fullText: String {
        Date.fullFormatter.string(from: self)
    }
}
