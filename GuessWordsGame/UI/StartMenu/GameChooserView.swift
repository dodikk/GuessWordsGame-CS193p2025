//
//  GameChooserView.swift
//  GuessWordsGame
//
//  Created by dodd on 06.10.2026.
//

import SwiftUI

struct GameChooserView: View
{
    @State
    private var selection: GuessWordGameEngine?
    
    @State
    private var searchTerms: String = ""
    
    @State
    private var selectedFilterOption: GameListHistoryView.FilterOptions = .all
    
    var body: some View
    {
        NavigationSplitView(columnVisibility: .constant(.all))
        {
            VStack
            {
                Picker("Games Filter", selection: $selectedFilterOption)
                {
                    ForEach(GameListHistoryView.FilterOptions.allCases.indices, id: \.self)
                    {
                        Text(GameListHistoryView.FilterOptions.allCases[$0].title)
                    }
                }
                
                GameListHistoryView(
                      searchTermsText: searchTerms
                    , filter         : selectedFilterOption
                    , selection      : $selection
                )
                .navigationTitle("My Games")
                .searchable(text: $searchTerms)
                .animation(.default, value: searchTerms)
            }
        }
        detail:
        {
            gameSplitViewDetails
        }
        .navigationSplitViewStyle(.balanced)
    } // body
    
    
    @ContentBuilder
    private var gameSplitViewDetails: some View
    {
        if let selection
        {
            GuessWordsGameView(game: selection)
        }
        else
        {
            Text("Choose a game!").font(.caption)
        }
    }
    
} // struct GameChooserView

#Preview(traits: .swiftData)
{
    GameChooserView()
}
