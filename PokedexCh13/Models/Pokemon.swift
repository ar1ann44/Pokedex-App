//
//  Pokemon.swift
//  PokedexCh13
//
//  Created by Ariana Osuna  on 30/11/26.
//

import Foundation

struct PokemonListResponse: Codable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [PokemonEntry]
}

struct PokemonEntry: Codable, Identifiable {
    let name: String
    let url: String

    var id: String { name }
    
    // the number is the last part of the url -> .../pokemon/25/ = 25
    var number: Int {
        let parts = url.split(separator: "/")
        return Int(parts.last ?? "") ?? 0
    }
    
    // small image of the pokemon, it uses the number
    var imageURL: URL? {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(number).png")
    }
}


//MARK: - Detail of one pokemon -> https://pokeapi.co/api/v2/pokemon/1/
// we only use the fields that we need, the JSON has a lot more
struct PokemonDetail: Codable {
    let id: Int
    let name: String
    let height: Int // decimeters (7 = 0.7 m)
    let weight: Int // hectograms (69 = 6.9 kg)
    let sprites: PokemonSprites
    let types: [PokemonTypeEntry]
}

// the images of the pokemon
struct PokemonSprites: Codable {
    let frontDefault: String? // in the JSON it is front_default
}

// "types": [ { "type": { "name": "grass" } } ]
struct PokemonTypeEntry: Codable {
    let type: PokemonType
}

struct PokemonType: Codable {
    let name: String
}
