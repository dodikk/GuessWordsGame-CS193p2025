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
    
    
    var body: some View
    {
        NavigationSplitView(columnVisibility: .constant(.all))
        {
            GameListHistoryView(
                searchTermsText: ""
              , filter         : .all
              , selection: $selection
            )
            .navigationTitle("My Games")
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
