//
//  PokemonDetailViewModel.swift
//  PokedexCh13
//
//  Created by Ariana Osuna  on 30/11/26.
//

import Foundation

@MainActor // High Priority in my app
@Observable // @Published & ObservableProtocol
class PokemonDetailViewModel{

    var detail:PokemonDetail?
    // starts in true, if the screen is empty the .task never runs
    var isLoading:Bool = true
    var errorMessage:String?

    //call your service
    private let pokemonAPI:PokemonAPI = PokemonAPI()

    // we use the url of the list to get the detail
    func load(pokemon:PokemonEntry) async {
        isLoading = true
        errorMessage = nil

        do{
            detail = try await pokemonAPI.fetchPokemonDetail(url: pokemon.url)
        }catch{
            errorMessage = "Could not load \(pokemon.name.capitalized)"
        }
        isLoading = false
    }
}
