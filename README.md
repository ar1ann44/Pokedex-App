# Pokedex (Part 2)

## Description
Pokedex is an iOS app made with SwiftUI. It downloads the first 151 Pokémon from the PokéAPI and shows them in a list with their sprite image and Pokédex number. When you tap a Pokémon, the app opens a detail screen and downloads more information about it: sprite, name, ID, types, height and weight.

Both screens have a loading state and an error message with a "Try again" button, so the app does not crash if the request fails. The project follows MVVM with a separate Service layer.

## APIs used
- **PokéAPI** (https://pokeapi.co) for the Pokémon data.
- **PokéAPI sprites** (images hosted on GitHub) for the small images in the list.

## Endpoints used
| Screen | Endpoint |
|---|---|
| List | `https://pokeapi.co/api/v2/pokemon?limit=151&offset=0` |
| Detail | `https://pokeapi.co/api/v2/pokemon/{id}` (for example `/pokemon/25`) |
| List images | `https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/{id}.png` |

## How the URLs are built (URLComponents and query items)
All the requests are built in `Services/PokemonAPI.swift` with `URLComponents`, no URL is hardcoded for a specific Pokémon.

**List:** the base URL is `https://pokeapi.co/api/v2/pokemon`. The `limit` and `offset` values are added as `URLQueryItem`s:
```swift
var components = URLComponents(string: baseURL)
components.queryItems = [
    URLQueryItem(name: "limit", value: String(limit)),   // 151
    URLQueryItem(name: "offset", value: String(offset))  // 0
]
// -> https://pokeapi.co/api/v2/pokemon?limit=151&offset=0
```

**Detail:** the ID of the selected Pokémon is added to the path:
```swift
var components = URLComponents(string: baseURL)
components.path += "/\(id)"
// -> https://pokeapi.co/api/v2/pokemon/25
```
The ID comes from the `url` of each Pokémon in the list (`.../pokemon/25/` -> `25`). If `limit` or `id` are not valid, or `components.url` is `nil`, the service throws a custom error (`PokemonAPIErrors.missingParams` or `.invalidURL`) instead of crashing.

## Codable modeling choices
I made one `Codable` struct for each part of the JSON that I need, with the same property names as the JSON so the decoder can match them. The list uses `PokemonListResponse` and `PokemonEntry` (name and url). For the detail, `PokemonDetail` only decodes `id`, `name`, `height`, `weight`, `sprites` and `types`, because the real response is very big and I do not need the rest. The nested parts of the JSON are small structs too: `PokemonSprites`, `PokemonTypeEntry` and `PokemonType`. I used `keyDecodingStrategy = .convertFromSnakeCase` so `front_default` in the JSON becomes `frontDefault` in Swift, and I made `frontDefault` optional because some Pokémon do not have an image.

## MVVM file structure
```
PokedexCh13/
├── Models/
│   └── Pokemon.swift                 -> Codable structs that match the JSON
├── Services/
│   └── PokemonAPI.swift              -> builds the URLs, calls the API with async/await and decodes the JSON
├── ViewModels/
│   ├── PokemonListViewModel.swift    -> state of the list: pokemons, isLoading, errorMessage
│   └── PokemonDetailViewModel.swift  -> state of the detail: detail, isLoading, errorMessage
└── Views/
    ├── PokemonListView.swift         -> list UI and PokemonRowView, NavigationLink to the detail
    └── PokemonDetailView.swift       -> detail UI
```

## Screenshots (navigation from the list to the detail)
| 1. List | 2. Tap Pikachu | 3. Tap Charizard |
|---|---|---|
| ![List](Screenshots/list.png) | ![Pikachu](Screenshots/detail-pikachu.png) | ![Charizard](Screenshots/detail-charizard.png) |

| Loading | List error | Detail error |
|---|---|---|
| ![Loading](Screenshots/loading.png) | ![List error](Screenshots/error.png) | ![Detail error](Screenshots/detail-error.png) |

## Known limitations
- Only the first 151 Pokémon are loaded, there is no pagination or search.
- The detail does not show base stats or abilities.
- The error message is the same for every problem (no internet, server error or bad data).
- There is no cache, so the app downloads the data again every time.

## How I would improve error handling in the future
I would show a different message for each error. For example, "No internet connection" when the device is offline, "The server is not responding" when the status code is not 200, and "Something went wrong" when the JSON can not be decoded. I would also try the request again automatically one or two times before showing the error, and save the last list in a cache so the user can still see the Pokémon without internet.
