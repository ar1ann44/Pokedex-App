//
//  PokemonListViewModel.swift
//  PokedexCh13
//
//  Created by Ariana Osuna  on 30/11/26.
//

import Foundation

@MainActor // High Priority in my app
@Observable // @Published & ObservableProtocol
class PokemonListViewModel{
    
    var pokemons:[PokemonEntry] = []
    var isLoading:Bool = false
    var errorMessage:String?
    
    //call your service
    private let pokemonAPI:PokemonAPI = PokemonAPI()
    
    func load() async {
        isLoading = true
        errorMessage = nil
        
        do{
            // the first 151 pokemon -> ?limit=151
            pokemons = try await pokemonAPI.fetchPokemonList(limit: 151)
            
            print(pokemons)
            
        }catch{
            errorMessage = "Could not load pokemon"
        }
        isLoading = false
        
        
        
    }
}
