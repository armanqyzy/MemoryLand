# Memory Land

This is our final project for the iOS course. We both spent time in the USA (Anara on Work and Travel, Louay as a YES exchange student) and had a lot of photos and stories from different places, so we made an app that puts them on one map.

## What it does

On the map you switch between Anara and Louay and see their places as numbered pins. The pins are connected by a dashed line in the order we visited them. Tap a pin and the map zooms in, then Open shows the memory.

On the memory screen you can swipe through the photos, open them full screen and switch between all memories of that place. You can add a new memory with photos from the gallery, edit it or delete it. Under the story there is a short "About this place" text from Wikipedia.

Other things:

- favorites (the heart), they stay after you close the app, same as the edits
- filter and sort for the map and the places list (category, state, favorites)
- share a memory
- Discover tab with 10 famous places in the USA from Wikipedia, you can filter them and pull down to refresh

## How we built it

Swift and UIKit with storyboards and Auto Layout. The map is MapKit with our own pins and a polyline for the route. Wikipedia info is loaded with URLSession and decoded with Codable. Edits and favorites are saved in UserDefaults, photos picked from the gallery go to the Documents folder. Kingfisher loads the pictures in Discover.

API we used: https://en.wikipedia.org/api/rest_v1/

## How to run

Clone the repo and open `MemoryLand/MemoryLand.xcodeproj` in Xcode. Xcode downloads Kingfisher by itself, it takes a minute the first time. Then pick any iPhone simulator with iOS 17 or newer and press Cmd+R.

Wikipedia parts need internet, everything else works offline.

## Team

Louay Ziani and Armankyzy Anara
