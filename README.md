# Pokedex (Part 1)

## Description
Pokedex is an iOS app made with SwiftUI. It downloads the first 151 Pokémon from the PokéAPI and shows them in a list with their sprite image and Pokédex number. When you tap a Pokémon you see its detail: image, number, name, types, height and weight.

The app shows a loading state while it downloads the data and an error message with a "Try again" button if the request fails, so it does not crash. You can also reload with the button in the top bar or by pulling down the list.

## API endpoint
- List: `https://pokeapi.co/api/v2/pokemon?limit=151&offset=0`
- Detail: the `url` that comes with each Pokémon in the list, for example `https://pokeapi.co/api/v2/pokemon/25/`
- Images: `https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/{number}.png`

## MVVM file structure
```
PokedexCh13/
├── Models/
│   └── Pokemon.swift                 -> Codable structs that match the JSON (PokemonListResponse, PokemonEntry, PokemonDetail...)
├── Services/
│   └── PokemonAPI.swift              -> calls the PokéAPI with URLSession and async/await, checks the status code and decodes the JSON
├── ViewModels/
│   ├── PokemonListViewModel.swift    -> state of the list: pokemons, isLoading, errorMessage. Calls the service
│   └── PokemonDetailViewModel.swift  -> state of the detail: detail, isLoading, errorMessage. Calls the service
└── Views/
    ├── PokemonListView.swift         -> UI of the list (and PokemonRowView for each row)
    └── PokemonDetailView.swift       -> UI of the detail
```
- **Views** only show the UI. They do not call the API.
- **ViewModels** hold the state of the screen and talk to the service.
- **Services** do the network calls and throw a custom error (`PokemonAPIErrors`) if something fails.
- **Models** are `Codable` structs with the same names as the JSON.

## Screenshots
| List | Detail | Detail |
|---|---|---|
| ![List](Screenshots/list.png) | ![Pikachu](Screenshots/detail.png) | ![Mewtwo](Screenshots/detail2.png) |

| Loading | Error |
|---|---|
| ![Loading](Screenshots/loading.png) | ![Error](Screenshots/error.png) |

## Known issues / unfinished parts
- The deployment target is iOS 27.2. To run it on an iOS 27.0 simulator, change Minimum Deployments to 27.0.
- The app loads all 151 Pokémon at once, there is no pagination or search yet.
- The detail only shows image, number, types, height and weight (no stats or abilities yet).
- `ContentView.swift` is the Xcode template and is not used.
