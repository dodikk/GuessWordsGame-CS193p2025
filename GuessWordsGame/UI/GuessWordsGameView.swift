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
            
            CodeWordView(codeWordData: game.masterCodeWord)
            
            Divider()
            
            CodeWordView(codeWordData: game.currentGuess)
            
            Button(
                  "Guess"
                , systemImage: "paperplane.circle"
                , action     : onSubmitButtonTapped
            )
            
        }
    }
    
    // MARK: - user input event handlers
    private func onRestartButtonTapped() -> Void
    {
        // game.restartGame()
        game = NewGameBuilder.gameForRandomLength(from: Words.shared)
    }
    
    private func onSubmitButtonTapped() -> Void
    {
        // TODO: make guess into master word
    }
}

#Preview
{
    GuessWordsGameView()
}
