//
//  PokemonListView.swift
//  PokedexCh13
//
//  Created by Ariana Osuna  on 30/11/26.
//


import SwiftUI

struct PokemonListView:View {
    @State var viewModel = PokemonListViewModel()
    
    var body: some View {
        NavigationStack{
            Group{
                if viewModel.isLoading {
                    ProgressView("Loading Pokemons...")
                    
                } else if let errorMessage = viewModel.errorMessage {
                    // show the error and a button to try again
                    ContentUnavailableView{
                        Label("Oops!", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Try again"){
                            Task{
                                await viewModel.load()
                            }
                        }
                    }
                    
                }else {
                    List(viewModel.pokemons) { pokemon in
                        // tap a pokemon to see the detail
                        NavigationLink{
                            PokemonDetailView(pokemon: pokemon)
                        }label: {
                            PokemonRowView(pokemon: pokemon)
                        }
                    }
                    // soft red background like a pokedex
                    .scrollContentBackground(.hidden)
                    .background(Color.red.opacity(0.08))
                    // pull down the list to reload
                    .refreshable {
                        await viewModel.load()
                    }
                }
            }
            // the title needs to be inside the NavigationStack
            .navigationTitle("Pokedex")
            .toolbar {
                // reload button in the top bar
                ToolbarItem(placement: .topBarTrailing) {
                    Button{
                        Task{
                            await viewModel.load()
                        }
                    }label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .tint(.red)
        .task {
            await viewModel.load()
        }
    }
}

// one row of the list: image, number and name
struct PokemonRowView:View {
    let pokemon:PokemonEntry
    
    var body: some View {
        HStack(spacing: 16){
            // small image inside a circle
            AsyncImage(url: pokemon.imageURL) { image in
                image
                    .resizable()
                    .scaledToFit()
            } placeholder: {
                ProgressView()
            }
            .frame(width: 56, height: 56)
            .background(Color.red.opacity(0.1))
            .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4){
                // number with 3 digits -> #001
                Text(String(format: "#%03d", pokemon.number))
                    .font(.caption)
                    .bold()
                    .foregroundStyle(.secondary)
                Text(pokemon.name.capitalized)
                    .font(.headline)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack{
        PokemonListView()
    }

}
