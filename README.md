# Memory Land

Our iOS final project. It shows the places two friends visited in the USA. You can see them on a map, open a place and read the stories and photos.

## What you can do

- Switch between Anara and Louay on the map
- See the trip route: places are connected in the order they were visited
- Tap a pin to zoom in, then Open to see the memories
- Filter the map and the places list (category, state, favorites, sort order)
- Swipe between all memories of a place
- Add a new memory, edit it or delete it (photos from the gallery too)
- Mark places as favorites; edits and favorites stay after restart
- Swipe photos and open them full screen
- Read about each place from Wikipedia ("About this place")
- Share a memory
- Browse tourist attractions in the Discover tab, filter them, pull down to refresh

## Built with

- Swift and UIKit
- Storyboards and Auto Layout
- MapKit (custom pins, route overlay)
- URLSession and Codable (Wikipedia REST API)
- UserDefaults for saving edits and favorites
- Kingfisher for loading images

## API

Place descriptions come from the Wikipedia REST API:
https://en.wikipedia.org/api/rest_v1/

## How to run

1. Clone the repo
2. Open `MemoryLand/MemoryLand.xcodeproj` in Xcode
3. Wait until Xcode downloads the packages (Kingfisher)
4. Pick an iPhone simulator (iOS 17 or newer) and press Cmd+R

You need internet for the Wikipedia info. Your own memories work offline.

## Team

- Louay Ziani
- Armankyzy Anara
