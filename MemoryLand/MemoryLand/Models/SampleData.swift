//
//  SampleData.swift
//  MemoryLand
//
//  Created by Louay Ziani on 06.12.2026.
//

import Foundation

/// Hard-coded friends, places and memories (the same ones as in the Figma screens).
/// Photo names are image names in Assets.xcassets.
///
/// `friends`, `anara` and `louay` are what the screens use: the data below with the
/// memories the user edited (saved by `MemoryStore`) put on top.
enum SampleData {

    static var friends: [Friend] { [anara, louay] }

    static var anara: Friend { MemoryStore.shared.applyingEdits(to: originalAnara) }

    static var louay: Friend { MemoryStore.shared.applyingEdits(to: originalLouay) }

    /// The friends exactly as written below, before any saved edits.
    /// `MemoryStore` reads the starting favorites from here.
    static let originalFriends: [Friend] = [originalAnara, originalLouay]

    // MARK: - Anara

    private static let originalAnara = Friend(
        name: "Anara",
        tagline: "Work and Travel",
        places: [
            Place(
                name: "Grand Canyon",
                location: "Arizona",
                wikipediaTitle: "Grand_Canyon_National_Park",
                latitude: 36.0544,
                longitude: -112.1401,
                visitDate: date(2026, 9, 5),
                coverPhotoName: "grand-canyon-1",
                isFavorite: true,
                memories: [
                    Memory(
                        title: "Grand Canyon National Park",
                        note: "We got there right before sunset and the whole canyon turned orange.",
                        date: date(2026, 9, 3),
                        categories: [.nature],
                        photoNames: ["grand-canyon-1", "grand-canyon-2", "grand-canyon-3"]
                    ),
                    Memory(
                        title: "South Kaibab sunrise hike",
                        note: "Woke up at 4 a.m. for the sunrise hike. Worth every minute of lost sleep.",
                        date: date(2026, 9, 4),
                        categories: [.nature, .roadTrip],
                        photoNames: ["grand-canyon-4"]
                    ),
                    Memory(
                        title: "Desert View Watchtower",
                        note: "Climbed the old stone tower for one last view before driving out.",
                        date: date(2026, 9, 5),
                        categories: [.roadTrip],
                        photoNames: ["grand-canyon-5"]
                    )
                ]
            ),
            Place(
                name: "New York City",
                location: "New York",
                wikipediaTitle: "New_York_City",
                latitude: 40.7128,
                longitude: -74.0060,
                visitDate: date(2026, 5, 18),
                coverPhotoName: "new-york-city-1",
                isFavorite: false,
                memories: [
                    Memory(
                        title: "Times Square at night",
                        note: "So many screens that it never felt like night.",
                        date: date(2026, 5, 14),
                        categories: [.city, .people],
                        photoNames: ["new-york-city-1", "new-york-city-2"]
                    ),
                    Memory(
                        title: "Central Park picnic",
                        note: "Bagels on the grass, zero plans for the afternoon.",
                        date: date(2026, 5, 15),
                        categories: [.nature, .food],
                        photoNames: ["new-york-city-3"]
                    ),
                    Memory(
                        title: "Brooklyn Bridge walk",
                        note: "Walked across at golden hour with the skyline in front of us.",
                        date: date(2026, 5, 16),
                        categories: [.city],
                        photoNames: ["new-york-city-4"]
                    ),
                    Memory(
                        title: "Dollar slice, West Village",
                        note: "Folded it in half like a real New Yorker.",
                        date: date(2026, 5, 17),
                        categories: [.food],
                        photoNames: ["new-york-city-5"]
                    ),
                    Memory(
                        title: "Statue of Liberty ferry",
                        note: "Windy, crowded and completely worth it.",
                        date: date(2026, 5, 18),
                        categories: [.city, .people],
                        photoNames: ["new-york-city-6"]
                    )
                ]
            ),
            Place(
                name: "Niagara Falls",
                location: "New York",
                wikipediaTitle: "Niagara_Falls",
                latitude: 43.0962,
                longitude: -79.0377,
                visitDate: date(2026, 7, 12),
                coverPhotoName: "niagara-falls-1",
                isFavorite: true,
                memories: [
                    Memory(
                        title: "Cave of the Winds",
                        note: "Blue ponchos, soaked shoes, and the loudest water I have ever heard.",
                        date: date(2026, 7, 11),
                        categories: [.nature, .people],
                        photoNames: ["niagara-falls-1", "niagara-falls-2"]
                    ),
                    Memory(
                        title: "Rainbow over the falls",
                        note: "Caught a full rainbow right at the edge of the falls.",
                        date: date(2026, 7, 12),
                        categories: [.nature],
                        photoNames: ["niagara-falls-3"]
                    )
                ]
            ),
            Place(
                name: "Las Vegas",
                location: "Nevada",
                wikipediaTitle: "Las_Vegas",
                latitude: 36.1699,
                longitude: -115.1398,
                visitDate: date(2026, 9, 8),
                coverPhotoName: "las-vegas-1",
                isFavorite: false,
                memories: [
                    Memory(
                        title: "Bellagio fountains",
                        note: "The fountain show at night, right after the desert drive.",
                        date: date(2026, 9, 8),
                        categories: [.city],
                        photoNames: ["las-vegas-1", "las-vegas-2", "las-vegas-3"]
                    )
                ]
            )
        ]
    )

    // MARK: - Louay

    private static let originalLouay = Friend(
        name: "Louay",
        tagline: "YES Exchange Alumnus",
        places: [
            Place(
                name: "Capitol Hill",
                location: "Washington DC",
                wikipediaTitle: "Capitol_Hill",
                latitude: 38.8899,
                longitude: -77.0091,
                visitDate: date(2023, 5, 20),
                coverPhotoName: "capitol-hill-1",
                isFavorite: true,
                memories: [
                    Memory(
                        title: "On the Capitol steps",
                        note: "First time seeing the Capitol in person. It is bigger than it looks in photos.",
                        date: date(2023, 5, 18),
                        categories: [.city, .education],
                        photoNames: ["capitol-hill-1", "capitol-hill-2"]
                    ),
                    Memory(
                        title: "Library of Congress",
                        note: "The reading room ceiling made me forget the whole tour.",
                        date: date(2023, 5, 19),
                        categories: [.education],
                        photoNames: ["capitol-hill-3"]
                    ),
                    Memory(
                        title: "National Mall at sunset",
                        note: "Walked the whole Mall with the group as the sun went down.",
                        date: date(2023, 5, 20),
                        categories: [.city, .people],
                        photoNames: ["capitol-hill-4"]
                    )
                ]
            ),
            Place(
                name: "Myrtle Beach",
                location: "South Carolina",
                wikipediaTitle: "Myrtle_Beach,_South_Carolina",
                latitude: 33.6891,
                longitude: -78.8867,
                visitDate: date(2023, 3, 26),
                coverPhotoName: "myrtle-beach-1",
                isFavorite: false,
                memories: [
                    Memory(
                        title: "First look at the Atlantic",
                        note: "Ran straight to the water with my shoes still on.",
                        date: date(2023, 3, 22),
                        categories: [.nature],
                        photoNames: ["myrtle-beach-1", "myrtle-beach-2"]
                    ),
                    Memory(
                        title: "Boardwalk evening",
                        note: "Arcades, lights and way too many funnel cakes.",
                        date: date(2023, 3, 23),
                        categories: [.food, .people],
                        photoNames: ["myrtle-beach-3"]
                    ),
                    Memory(
                        title: "Sunrise on the pier",
                        note: "Nobody else was awake, so the beach was ours.",
                        date: date(2023, 3, 24),
                        categories: [.nature],
                        photoNames: ["myrtle-beach-4"]
                    ),
                    Memory(
                        title: "Beach volleyball",
                        note: "Lost badly. Had the best time anyway.",
                        date: date(2023, 3, 25),
                        categories: [.people],
                        photoNames: ["myrtle-beach-5"]
                    ),
                    Memory(
                        title: "Seafood last night",
                        note: "Fried shrimp for the whole table on our last evening.",
                        date: date(2023, 3, 26),
                        categories: [.food],
                        photoNames: ["myrtle-beach-2"]
                    )
                ]
            ),
            Place(
                name: "HHS Prom",
                location: "Hope, Arkansas",
                wikipediaTitle: "Hope,_Arkansas",
                latitude: 33.6671,
                longitude: -93.5911,
                visitDate: date(2023, 4, 21),
                coverPhotoName: "hhs-prom-1",
                isFavorite: true,
                memories: [
                    Memory(
                        title: "HSS Prom",
                        note: "First Prom with Elsa and Feryel. First Dance at Hope High School. Everyone looked so good. Real American High School experience.",
                        date: date(2023, 4, 21),
                        categories: [.education, .people],
                        photoNames: ["hhs-prom-1", "hhs-prom-2", "hhs-prom-3"]
                    ),
                    Memory(
                        title: "Getting ready for prom",
                        note: "Half the evening went into fixing ties and taking photos before we even left.",
                        date: date(2023, 4, 21),
                        categories: [.people],
                        photoNames: ["hhs-prom-4", "hhs-prom-5"]
                    )
                ]
            ),
            Place(
                name: "I just graduado",
                location: "Brinkley, Arkansas",
                wikipediaTitle: "Brinkley,_Arkansas",
                latitude: 34.8887,
                longitude: -91.1940,
                visitDate: date(2023, 5, 12),
                coverPhotoName: "graduation-1",
                isFavorite: false,
                memories: [
                    Memory(
                        title: "I just graduado",
                        note: "The emotional dusk of my fun-filled school year. I am gonna miss my classmates and of course my favorite teachers!!! 10 year reunion in 2033 : WE WILL BE THERE!!!",
                        date: date(2023, 5, 12),
                        categories: [.education, .people],
                        photoNames: ["graduation-1", "graduation-2", "graduation-3", "graduation-4",
                                     "graduation-5", "graduation-6", "graduation-7"]
                    )
                ]
            ),
            Place(
                name: "Smithsonian National Museum",
                location: "Washington DC",
                wikipediaTitle: "Smithsonian_Institution",
                latitude: 38.8913,
                longitude: -77.0261,
                visitDate: date(2023, 2, 17),
                coverPhotoName: "smithsonian-1",
                isFavorite: false,
                memories: [
                    Memory(
                        title: "Smithsonian with the exchange group",
                        note: "Spent the whole afternoon inside and still did not see half of it.",
                        date: date(2023, 2, 17),
                        categories: [.education, .people],
                        photoNames: ["smithsonian-1", "smithsonian-2", "smithsonian-3", "smithsonian-4"]
                    ),
                    Memory(
                        title: "YES group in DC",
                        note: "The whole Moroccan YES group together, flag and all.",
                        date: date(2023, 2, 16),
                        categories: [.people],
                        photoNames: ["yes-group-1", "yes-group-2"]
                    )
                ]
            )
        ]
    )

    // MARK: - Helpers

    private static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        DateComponents(calendar: Calendar(identifier: .gregorian), year: year, month: month, day: day, hour: 12).date ?? Date()
    }
}
