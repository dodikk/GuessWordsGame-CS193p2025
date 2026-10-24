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
                gamesFilterPickerView
                
                GameListHistoryView(
                      searchTermsText: searchTerms
                    , filter         : selectedFilterOption
                    , selection      : $selection
                )
//                .navigationTitle("My Games")
//                .navigationBarTitleDisplayMode(.inline)
                .animation(.default, value: searchTerms)
            } // VStack
            .searchable(
                    text     : $searchTerms
                  , placement: .navigationBarDrawer
                  , prompt   : "Master word or some guess"
            )
        } // NavigationSplitView
        detail:
        {
            gameSplitViewDetails
        }
        .navigationSplitViewStyle(.balanced)
        
        
    } // body
    
    @ViewBuilder
    private var gamesFilterPickerView: some View
    {
        Picker("Games Filter", selection: $selectedFilterOption)
        {
            ForEach(GameListHistoryView.FilterOptions.allCases, id: \.self)
            {
                Text($0.title).tag($0)
            } // ForEach
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }
    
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

//#Preview(traits: .swiftData)
//{
//    GameChooserView()
//}
