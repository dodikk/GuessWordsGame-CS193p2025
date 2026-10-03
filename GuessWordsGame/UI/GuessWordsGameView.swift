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
    
    
    @State private var selection: Int = 0
    
    
    // MARK: - body
    var body: some View
    {
        VStack
        {
            Button(
//                  "New Game"
//                , systemImage: "arrow.circlepath"
                  action     : onRestartButtonTapped
                , label:
                {
                    HStack {
                        Image(systemName: "arrow.circlepath")
                        Text("New Game")
                    }
                    .frame(
                        // inside custom Button.Label to force width fullscreen
                        maxWidth: .infinity
                    )
                }
            )
            .frame(minHeight: 60)
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 10)
            
            CodeWordView(codeWordData: game.masterCodeWord)
            .padding(.horizontal, 10)
            
            Divider().padding(0)
            
            CodeWordView(codeWordData: game.currentGuess, selection: $selection)
            .padding(.horizontal, 10)
            
            Button(
//                  "Guess"
//                , systemImage: "paperplane.circle"
                  action     : onSubmitButtonTapped
                , label:
                {
                    HStack {
                        Image(systemName: "paperplane.circle")
                        Text("Guess")
                    }
                    .frame(
                        // inside custom Button.Label to force width fullscreen
                        maxWidth: .infinity
                    )
                }
            )
            .buttonStyle(.borderedProminent)
            .frame(minHeight: 60)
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
//                .background(in: Rectangle())
//                .backgroundStyle(.cyan)
                .padding()
            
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
