//
//  PokemonDetailView.swift
//  PokedexCh13
//
//  Created by Ariana Osuna  on 30/11/26.
//

import SwiftUI

struct PokemonDetailView:View {

    // the pokemon that we tapped in the list (name + url)
    let pokemon:PokemonEntry

    // the view model talks to the service, the view only shows the UI (MVVM)
    @State var viewModel = PokemonDetailViewModel()

    // a color for every type (the most common ones)
    func typeColor(_ type:String) -> Color {
        switch type {
        case "fire": return .orange
        case "water": return .blue
        case "grass": return .green
        case "electric": return .yellow
        case "poison": return .purple
        case "bug": return .mint
        case "flying": return .cyan
        case "ground": return .brown
        default: return .gray
        }
    }
    
    var body: some View {
        Group{
            if viewModel.isLoading {
                ProgressView("Loading...")

            } else if let errorMessage = viewModel.errorMessage {
                // show the error and a button to try again
                ContentUnavailableView{
                    Label("Oops!", systemImage: "wifi.exclamationmark")
                } description: {
                    Text(errorMessage)
                } actions: {
                    Button("Try again"){
                        Task{
                            await viewModel.load(pokemon: pokemon)
                        }
                    }
                }

            } else if let detail = viewModel.detail {
                ScrollView{
                    VStack(spacing: 16){

                        // image from the internet
                        AsyncImage(url: URL(string: detail.sprites.frontDefault ?? "")) { image in
                            image
                                .resizable()
                                .scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 200, height: 200)
                        // red circle behind the image
                        .background(Color.red.opacity(0.1))
                        .clipShape(Circle())

                        Text(String(format: "#%03d", detail.id))
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        Text(detail.name.capitalized)
                            .font(.largeTitle)
                            .bold()

                        // types: grass, poison, fire...
                        HStack{
                            ForEach(detail.types, id: \.type.name) { item in
                                Text(item.type.name.capitalized)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundStyle(.white)
                                    .background(typeColor(item.type.name))
                                    .clipShape(Capsule())
                            }
                        }

                        // height in meters and weight in kilograms, inside a white card
                        HStack(spacing: 40){
                            VStack{
                                Text("\(Double(detail.height) / 10, specifier: "%.1f") m")
                                    .font(.title3)
                                    .bold()
                                Text("Height")
                                    .foregroundStyle(.secondary)
                            }
                            VStack{
                                Text("\(Double(detail.weight) / 10, specifier: "%.1f") kg")
                                    .font(.title3)
                                    .bold()
                                Text("Weight")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding()
                }
            }
        }
        // soft red background like the list
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.red.opacity(0.08))
        .navigationTitle(pokemon.name.capitalized)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load(pokemon: pokemon)
        }
    }
}

#Preview {
    NavigationStack{
        PokemonDetailView(pokemon: PokemonEntry(name: "bulbasaur", url: "https://pokeapi.co/api/v2/pokemon/1/"))
    }
}
