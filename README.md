# Memory Land

A map of the places two friends visited in the USA, with their photos and stories, plus famous US attractions loaded from Wikipedia.

Team: Armankyzy Anara and Louay Ziani

## Why we made it

We both spent time in the USA (Anara on Work and Travel, Louay as a YES exchange student) and had a lot of photos and stories from different places, so we made an app that puts them on one map.

## What it does

On the map you switch between Anara and Louay and see their places as numbered pins. The pins are connected by a dashed line in the order we visited them. Tap a pin and the map zooms in, then Open shows the memory.

On the memory screen you can swipe through the photos, open them full screen, zoom in and switch between all memories of that place. You can add a new memory with photos from the gallery, edit it or delete it. Under the story there is a short "About this place" text from Wikipedia.

Other things:

- favorites (the heart), they stay after you close the app, same as the edits
- filter and sort for the map and the places list (category, state, favorites)
- share a memory or an attraction
- Discover tab with 10 famous places in the USA from Wikipedia, with a detail screen, filter and pull to refresh

## API

Wikipedia REST API, the page summary endpoint (`/page/summary/{title}`). No key is needed.

Documentation: https://en.wikipedia.org/api/rest_v1/

## Swift packages

- **Kingfisher** (https://github.com/onevcat/Kingfisher). Loads the photos of the attractions from Wikipedia URLs. We picked it because it caches images, so the list doesn't download the same picture again when you scroll, and it cancels the download when a cell is reused, so a cell never shows a wrong picture. It can also shrink a big picture to the size of the image view, which saves memory.

## Screenshots

Taken on an iPhone 16 Pro Max. The pins on the map are numbered by date and joined by the trip line.

| Map (Louay) | Map (Anara) | Filter & sort on the map |
|---|---|---|
| ![](Screenshots/map.png) | ![](Screenshots/map-anara.png) | ![](Screenshots/map-filter.png) |

| Memory | Another memory | Full screen photo |
|---|---|---|
| ![](Screenshots/memory.png) | ![](Screenshots/memory-2.png) | ![](Screenshots/photo-viewer.png) |

| New memory | Edit memory | Friends |
|---|---|---|
| ![](Screenshots/add-memory.png) | ![](Screenshots/edit-memory.png) | ![](Screenshots/friends.png) |

| Places list | Places loading | Favorites only |
|---|---|---|
| ![](Screenshots/places.png) | ![](Screenshots/places-loading.png) | ![](Screenshots/places-favorites.png) |

| Discover | Discover loading | Pull to refresh |
|---|---|---|
| ![](Screenshots/discover.png) | ![](Screenshots/discover-loading.png) | ![](Screenshots/discover-refresh.png) |

| Discover filter | Attraction | Read on Wikipedia |
|---|---|---|
| ![](Screenshots/discover-filter.png) | ![](Screenshots/attraction.png) | ![](Screenshots/wikipedia.png) |

| Discover error (no internet) | About card error (no internet) | Launch screen |
|---|---|---|
| ![](Screenshots/discover-error.png) | ![](Screenshots/about-error.png) | ![](Screenshots/launch.png) |

## Who did what

**Louay**
- networking: `WikiService`, `PlaceInfoLoading` protocol, `MockPlaceInfoService`, `PlaceInfo` with Codable and CodingKeys
- data models: `Place`, `Memory`, `Friend`, `Category`, `SortOrder`, `ScreenState`, `SampleData`
- saving favorites and edits: `MemoryStore` (UserDefaults)
- places list with custom cells and the filter & sort sheet (`PlaceFiltering`, closure back to the list)
- attraction cell and attraction detail screen, map pins (`NumberedMapAnnotationView`, `PlaceMapCardView`)

**Anara**
- Figma design, theme, fonts, storyboards and Auto Layout
- map screen: MapKit, pins, trip route, filter on the map
- memory screen: photos, switching memories, "About this place" card
- edit form: add, edit and delete a memory, photo picker, custom delegate protocol back to the memory screen
- full screen photo viewer with zoom, Friends screen, Discover screen, navigation (tab bar, swipe back)

## How to run

Clone the repo and open `MemoryLand/MemoryLand.xcodeproj` in Xcode. Xcode downloads Kingfisher by itself, it takes a minute the first time. Then pick any iPhone simulator with iOS 17 or newer and press Cmd+R.

Wikipedia parts need internet, everything else works offline.
