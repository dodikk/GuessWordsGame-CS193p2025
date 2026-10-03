//
//  GuessWordsGameView.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import SwiftUI

struct GuessWordsGameView: View
{
//    // MARK: Data In
//    @Environment(\.words) var words
    
    // MARK: Data owned by me
    @State
    public private(set) var game: GuessWordGameEngine =
        NewGameBuilder.gameForRandomLength(from: Words.shared)
    
    // MARK: - body
    var body: some View
    {
        VStack
        {
            Button(
                  "New Game"
                , systemImage: "arrow.circlepath"
                , action     : onRestartButtonTapped
            )
            .padding(.horizontal, 10)
            
            CodeWordView(codeWordData: game.masterCodeWord)
            .padding(.horizontal, 10)
            
            Divider().padding(0)
            
            CodeWordView(codeWordData: game.currentGuess)
            .padding(.horizontal, 10)
            
            Button(
                  "Guess"
                , systemImage: "paperplane.circle"
                , action     : onSubmitButtonTapped
            )
            .padding(.horizontal, 10)
            
            Divider()
            
            ScrollView
            {
                ForEach(game.attemptHistory.indices.reversed(), id: \.self)
                {
                    attemptIndex in
                    
                    CodeWordView(
                        codeWordData: game.attemptHistory[attemptIndex]
                    )
                    .padding(.horizontal, 10)
                    
                } // ForEach
            } // ScrollView
            
            GameKeyboardView()
                .background(in: Rectangle())
                .backgroundStyle(.cyan)
            
        } // VStack
    } // body
    
    // MARK: - user input event handlers
    private func onRestartButtonTapped() -> Void
    {
        // game.restartGame()
        game = NewGameBuilder.gameForRandomLength(from: Words.shared)
    }
    
    private func onSubmitButtonTapped() -> Void
    {
        game.submitCurrentGuess()
    }
}

#Preview
{
    GuessWordsGameView()
}
