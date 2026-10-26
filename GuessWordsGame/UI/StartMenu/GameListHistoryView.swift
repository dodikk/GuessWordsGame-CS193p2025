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
    @Environment(\.modelContext) var modelContext
        
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass  ) private var verticalSizeClass
    
    // MARK: - Data IN
    @Binding
    public private(set) var selection: GuessWordGameEngine?
    
//    @State
//    private var dataActorBackground: CodeWordEditActor?
//    
//    @State
//    private var dataActorMain: CodeWordEditActor?
    
    // MARK: - Data owned by me
    private var games: Array<GuessWordGameEngine>
    {
        rawGames.map
        {
            GuessWordGameEngine(gameOnDisk: $0)
        }
    }
    
        
    
    private var sortedGames: Array<GuessWordGameEngine>
    {
        // TODO: replace with SwiftData sortDescriptor
        
        return games.sorted
        {
            $0.timestampLastPlayedAt > $1.timestampLastPlayedAt
        }
    }
    
    
    @State
    private var newGameMasterWord: String? = nil
    private var showGameEditor: Binding<Bool>
    {
        Binding<Bool>(
            get: { newGameMasterWord != nil },
            set:
            {
                newValue in
                
                if !newValue
                {
                    newGameMasterWord = nil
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
        Group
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
                    , !games.contains(where: { $0.gameOnDisk == selection.gameOnDisk })
                {
                    self.selection = sortedGames.first
                }
            }
            .onAppear
            {
                if (horizontalSizeClass != .compact)
                {
                    //
                    // causes unwanted side-effects on iphone
                    // need this logic on ipad
                    // therefore if
                    //
                    newGameMasterWord = nil
                    selection = self.sortedGames.first
                }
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
                ToolbarItem(placement: .principal)
                {
                    // Explicit view for flexible customization
                    // =====
                    // .navigationTitle("My Games")
                    // .navigationBarTitleDisplayMode(.inline)
                    // =====
                    //
                    Text("My Games").font(.title)
                }
                .visibilityPriority(.high)
                
                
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
                .visibilityPriority(.high)
                
            } // List.toolbar
        } // Group
//        .task
//        {
//            self.dataActorBackground =
//                // await DataActorFactory.shared.getDataActorBuilder()()
//                CodeWordEditActor(modelContainer: DataActorFactory.shared.sharedModelContainer)
//            
////            self.dataActorMain = await DataActorFactory.shared.getDataActorBuilderWithMainContext()()
//        }
        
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
        if let newGameMasterWord
        {
            GameEditorView(initialMasterCodeWord: newGameMasterWord)
            {
                masterCodeUserInput in
                
                Task
                {
                    let dataActor = CodeWordEditActor(
                        modelContainer: DataActorFactory.shared.sharedModelContainer
                    )
                    
                    do
                    {
                        try await dataActor.createGameWithMasterCodeWord(masterCodeUserInput)
                    }
                    catch
                    {
                        print("[error] [SwiftData] dataActor.createGameWithMasterCodeWord() \(error)")
                    }
                } // Task
            } // GameEditorView
         
        } // if let newGame
    } // @ViewBuilder var gameEditor
    
    
    private func removeGame(_ singleGame: GuessWordGameEngine)
    {
        Task
        {
            let dataActor = CodeWordEditActor(
                modelContainer: DataActorFactory.shared.sharedModelContainer
            )
            
            do
            {
                try await dataActor.deleteSingleGameRecord(id: singleGame.gameOnDisk.gameId)
            }
            catch
            {
                print("[error] [SwiftData] dataActor.deleteSingleGameRecord() \(error)")
            }
        }
    }
    
    private func removeItemAtSortedIndex(_ indexesToDelete: IndexSet) -> Void
    {
        let idsToDelete = indexesToDelete.map { sortedGames[$0].gameOnDisk.gameId }
        
        Task
        {
            let dataActor = CodeWordEditActor(
                modelContainer: DataActorFactory.shared.sharedModelContainer
            )
            
            do
            {
                try await dataActor.deleteMultipleGameRecords(multipleIds: idsToDelete)
            }
            catch
            {
                print("[error] [SwiftData] dataActor.deleteMultipleGameRecords() \(error)")
            }
        }
    }
    
    
    private func didTapNewGameButton() -> Void
    {
        withAnimation
        {
            // TODO: maybe move to actor
            self.newGameMasterWord = NewGameBuilder.generateTextOfRandomLength(from: Words.shared)
        }
    }
} // struct GameListHistoryView

#Preview(traits: .swiftData)
{
    @Previewable @State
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
