//
//  PokemonAPI.swift
//  PokedexCh13
//
//  Created by Ariana Osuna  on 30/11/26.
//

import Foundation

enum PokemonAPIErrors:Error{
    case invalidURL
    case missingParams
    case invalidResponse
}


struct PokemonAPI{


    // Requirements
    // URL
    // DATA AND RESPONSE
    // MODELS

    private let baseURL = "https://pokeapi.co/api/v2/pokemon"

        // 1. Build the URL with query params  ->  ?limit=20&offset=0
        func fetchPokemonList(limit:Int = 20, offset:Int = 0) async throws -> [PokemonEntry] {

            // limit needs to be 1 or more and offset can not be negative
            guard limit > 0, offset >= 0 else {
                throw PokemonAPIErrors.missingParams
            }

            // URLComponents adds the ?limit=20&offset=0 to the base url
            guard var components = URLComponents(string: baseURL) else {
                throw PokemonAPIErrors.invalidURL
            }
            components.queryItems = [
                URLQueryItem(name: "limit", value: String(limit)),
                URLQueryItem(name: "offset", value: String(offset))
            ]

            guard let url:URL = components.url else {
                throw PokemonAPIErrors.invalidURL
            }


            // 2. Call the API
            let (data, response) = try await URLSession.shared.data(from: url)

            // 3. Check the status code
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                throw PokemonAPIErrors.invalidResponse
            }



            // 4. Decode JSON -> Model
            let decoded = try JSONDecoder().decode(PokemonListResponse.self, from: data)
            return decoded.results
        }


        //MARK: - Detail of one pokemon -> https://pokeapi.co/api/v2/pokemon/{id}
        func fetchPokemonDetail(id:Int) async throws -> PokemonDetail {

            // the id needs to be 1 or more
            guard id > 0 else {
                throw PokemonAPIErrors.missingParams
            }

            // 1. Build the URL with URLComponents -> base url + "/25"
            guard var components = URLComponents(string: baseURL) else {
                throw PokemonAPIErrors.invalidURL
            }
            components.path += "/\(id)"

            guard let url:URL = components.url else {
                throw PokemonAPIErrors.invalidURL
            }

            // 2. Call the API
            let (data, response) = try await URLSession.shared.data(from: url)

            // 3. Check the status code
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                throw PokemonAPIErrors.invalidResponse
            }

            // 4. Decode JSON -> Model
            // convertFromSnakeCase changes front_default (JSON) to frontDefault (Swift)
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(PokemonDetail.self, from: data)
        }


}
