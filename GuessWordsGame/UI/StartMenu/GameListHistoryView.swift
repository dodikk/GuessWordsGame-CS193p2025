//
//  GameListHistoryView.swift
//  GuessWordsGame
//
//  Created by dodd on 08.10.2026.
//

import SwiftUI
import SwiftData

public struct GameListHistoryView: View
{
    // MARK: - Data IN
    @Binding
    public private(set) var selection: GuessWordGameEngine?
    
    // MARK: - Data owned by me
    @State
    private var games: Array<GuessWordGameEngine> = []
    
    @State
    private var newGame: GuessWordGameEngine? = nil
        
    
    private var sortedGames: Array<GuessWordGameEngine>
    {
        return games.sorted
        {
            $0.timestampLastPlayedAt > $1.timestampLastPlayedAt
        }
    }
    
    
    private var showGameEditor: Binding<Bool>
    {
        Binding<Bool>(
            get: { newGame != nil },
            set:
            {
                newValue in
                
                if !newValue
                {
                    newGame = nil
                }
            }
        )
    }
    
    @Query
    private var rawGames: [GameEntity]
    
    // MARK: - init
    public init(
          searchTermsText: String
        , filter         : FilterOptions
        , selection      : Binding<GuessWordGameEngine?>
    )
    {
        let normalizedSearchText: String = searchTermsText
            .trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
            .uppercased()
        
        self._selection = selection
        
        let isFilterAllowsAll = filter == FilterOptions.all
        let isFilterCompletedChosen = filter == FilterOptions.onlyCompleted
        
        let predicate = #Predicate<GameEntity>
        {
            game in
            
            (
                    normalizedSearchText.isEmpty
                 || game.masterCodeWord.wordText.contains(normalizedSearchText)
                 || game.attemptHistory.filter
                    {
                        $0.wordText.contains(normalizedSearchText)
                    }.count > 0
            )
            &&
            (
                      isFilterAllowsAll
                   || (isFilterCompletedChosen && game.isGameOver)
            )
        }

        _rawGames = Query(
              filter: predicate
            , sort  : \GameEntity.timestampLastPlayedAt
            , order : .reverse
        )
    }
    
    // MARK: - Body
    public var body: some View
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
        .listStyle(.plain)
        .onChange(of: games)
        {
            if let selection
             , !games.contains(selection)
            {
                self.selection = sortedGames.first
            }
        }
        .onAppear
        {
            newGame   = nil
            selection = self.sortedGames.first
        }
        .onDisappear
        {
            // IDLE: flags cleanup here causes nav back
        }
        .overlay
        {
            if games.isEmpty
            {
                noDataPlaceholderView
            }
        } // List.overlay
        //
        // TODO: uncomment and figure out copy semantics of swift-data
        //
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
                .sheet(isPresented: showGameEditor)
                {
                    gameEditor
                }
            }
        } // List.toolbar
    } // var body
    
    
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
    } // func summaryViewForGame
    
    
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
    
    @ViewBuilder
    private var gameEditor: some View
    {
        if let newGame
        {
            let newGameDeepCopy = GuessWordGameEngine(masterCodeWord: newGame.masterCodeWord)
            GameEditorView(game: newGameDeepCopy)
            {
                games.append(newGameDeepCopy)
                selection = newGameDeepCopy
            }
        }
    } // var gameEditor
    
    
    private func removeGame(_ singleGame: GuessWordGameEngine)
    {
        withAnimation
        {
            games.removeAll(where:  { $0 == singleGame })
            // Note: self.selection updated in List.onChange()
        }
    }
    
    private func removeItemAtSortedIndex(_ indexesToDelete: IndexSet) -> Void
    {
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
        
        withAnimation
        {
            // modify the state and UI
            games.remove(atOffsets: rawDataIndices)
            // Note: self.selection updated in List.onChange()
        }
    } // removeItemAtSortedIndex()
    
    
    private func didTapNewGameButton() -> Void
    {
        let tmpNewGame = NewGameBuilder.gameForRandomLength(from: Words.shared)
        
        withAnimation
        {
            newGame = tmpNewGame
            // games.append(tmpNewGame)
        }
    }
    
}

#Preview(traits: .swiftData)
{
    @Previewable
    @State
    var selection: GuessWordGameEngine? = nil
    
    NavigationStack
    {
        GameListHistoryView(
              searchTermsText: ""
            , filter         : .all
            , selection      : $selection
        )
    }
}
