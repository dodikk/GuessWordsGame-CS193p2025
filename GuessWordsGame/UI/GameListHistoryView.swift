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
    
    private var sortedGames: Array<GuessWordGameEngine>
    {
        return games.sorted
        {
            $1.timestampLastPlayedAt > $0.timestampLastPlayedAt
        }
    }
    
    var body: some View
    {
        NavigationStack
        {
            List(sortedGames)
            {
                singleGame in
                
                NavigationLink(value: singleGame)
                {
                    GameSummaryView(game: singleGame)
                }
            }
            .navigationDestination(for: GuessWordGameEngine.self)
            {
                GuessWordsGameView(game: $0)
            }
            .listStyle(.plain)
            .toolbar
            {
                ToolbarItem(placement: .primaryAction)
                {
                    Button(
                          action: didTapNewGameButton
                        , label:
                        {
                            Text("New Game").font(.title2)
                        }
                    )
                }
                
                ToolbarItem(placement: .secondaryAction)
                {
                    EditButton()
                }
            }
        } // NavigationStack
    } // body
    
    private func didTapNewGameButton() -> Void
    {
        // IDLE
    }
    
} // struct GameListHistoryView

#Preview
{
    GameListHistoryView()
}
