//
//  GameListHistoryView.swift
//  GuessWordsGame
//
//  Created by dodd on 06.10.2026.
//

import SwiftUI

struct GameListHistoryView: View
{
    @State
    private var games: Array<GuessWordGameEngine> = []
    
    @State
    private var newGame: GuessWordGameEngine? = nil
    
    @State
    private var showNewGame: Bool = false

    @State private var selection: GuessWordGameEngine?
    
    
    private var sortedGames: Array<GuessWordGameEngine>
    {
        return games.sorted
        {
            $0.timestampLastPlayedAt > $1.timestampLastPlayedAt
        }
    }
    
    
    var body: some View
    {
        NavigationSplitView(columnVisibility: .constant(.all))
        {
            List(selection: $selection)
            {
                ForEach(sortedGames)
                {
                    singleGame in
                    summaryViewForGame(singleGame)
                } // ForEach
                .onDelete(perform: removeItemAtSortedIndex)
            } // List
//            .navigationDestination(for: GuessWordGameEngine.self)
//            {
//                // Note: no longer needed as long as
//                //       self.selection and NavigationSplitView.detali
//                //       are used instead
//                GuessWordsGameView(game: $0)
//            }
            .navigationDestination(isPresented: $showNewGame)
            {
                if let newGame
                {
                    GuessWordsGameView(game: newGame)
                }
            }
            .listStyle(.plain)
            .onAppear
            {
                showNewGame = false
                newGame     = nil
                selection   = self.sortedGames.first
            }
            .onDisappear
            {
                // IDLE: cleanup here causes nav back
            }
            .overlay
            {
                if games.isEmpty
                {
                    noDataPlaceholderView
                }
            } // List.overlay
            .toolbar
            {
                ToolbarItem(placement: .primaryAction)
                {
                    Button(
                          action: didTapNewGameButton
                        , label:
                        {
                            Image(systemName: "plus.app").font(.title)
                        }
                    )
                    .frame(minWidth: 40, minHeight: 40)
                }
            } // List.toolbar

        } // NavigationStack
        detail:
        {
            gameSplitViewDetails
        }
        
        .navigationSplitViewStyle(.balanced)
    } // body
    
    @ViewBuilder
    private func summaryViewForGame(
        _ singleGame: GuessWordGameEngine
    ) -> some View
    {
        NavigationLink(value: singleGame)
        {
            GameSummaryView(game: singleGame)
        }
        .contextMenu
        {
            Button("Delete", systemImage: "minus.circle", role: .destructive)
            {
                removeGame(singleGame)
            }
        }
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
        
    @ViewBuilder
    private var noDataPlaceholderView: some View
    {
        VStack
        {
            Text("You have no games yet").font(.title)
            Button(
                //
                // TODO: when invoked from here, some extra popovers happen on toolbar
                //
                  action: didTapNewGameButton
                , label:
                {
                    Text("Create New Game")
                        .font(.title2)
                        .padding(.horizontal)
                        .frame(
                            // inside custom Button.Label to force width fullscreen
                            minHeight: 40
                        )
                }
            )
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
        } // VStack
    } // var noDataPlaceholderView
    
    private func didTapNewGameButton() -> Void
    {
        let tmpNewGame = NewGameBuilder.gameForRandomLength(from: Words.shared)
        
        newGame = tmpNewGame
        games.append(tmpNewGame)
        
        showNewGame = true
    }
    
    private func removeGame(_ singleGame: GuessWordGameEngine)
    {
        games.removeAll(where:  { $0 == singleGame })
        if (selection == singleGame)
        {
            selection = sortedGames.first
        }
    }
    
    private func removeItemAtSortedIndex(_ indexesToDelete: IndexSet) -> Void
    {
        // prepare selection logic
        var needsUnselect = false
        if let selection
         , let indexOfSelection = sortedGames.firstIndex(of: selection)
        {
            needsUnselect = indexesToDelete.contains(indexOfSelection)
        }
        
        // convert from self.sortedGames.index ==> self.games.index
        let rawDataIndicesArr = indexesToDelete.map
        {
            let item = sortedGames[$0]
            let rawIndex = games.firstIndex(of: item)
            return rawIndex
        }
        var rawDataIndices = IndexSet()
        rawDataIndicesArr.forEach
        {
            if let singleIndex = $0
            {
                rawDataIndices.insert(singleIndex)
            }
        }
        
        // modify the state and UI
        games.remove(atOffsets: rawDataIndices)
        if needsUnselect
        {
            selection = sortedGames.first
        }
        
    } // removeItemAtSortedIndex()
    
} // struct GameListHistoryView

#Preview
{
    GameListHistoryView()
}
