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
    @Environment(\.dismiss) private var dismiss
    
    // MARK: Data In
    public private(set) var game: GuessWordGameEngine
    
    
    // MARK: Data owned by me
    @State
    private var selection: Int = 0
    
    // MARK: Data owned by me
    @State
    private var _isRestarting = false
    
    @State
    private var _wordValidator = UITextChecker()
    
    
    // MARK: - body
    var body: some View
    {
        VStack(alignment: .center)
        {
            Group
            {
                //
                // T4-1. restarting a game is no longer allowed
                //
//                Button(
//                      action: onRestartButtonTapped
//                    , label:
//                        {
//                            HStack
//                            {
//                                Image(systemName: "arrow.circlepath")
//                                Text("New Game")
//                            }
//                            .frame(
//                                // inside custom Button.Label to force width fullscreen
//                                maxWidth: .infinity
//                            )
//                        }
//                )
//                .frame(minHeight: 60)
//                .buttonStyle(.borderedProminent)
//                .padding(.horizontal, 10)
                
                CodeWordView(codeWordData: game.masterCodeWord)
                    .padding(.horizontal, 10)
                
                Divider().padding(0)
            } // group
            
            if (game.isGameOver)
            {
                Group
                {
                    Text("Congratulations!!! You have won!!!")
                    .font(.system(size: 22))
                    .multilineTextAlignment(.center)
                    
                    Text("Turns used: \(game.attemptHistory.count)")
                    .font(.system(size: 16))
                    .multilineTextAlignment(.leading)
                    
                }
                .padding(.horizontal)
                .opacity(_isRestarting ? 0 : 1)
                .transition(
                    .asymmetric(
                          insertion: .move(edge: .leading)
                        , removal  : .move(edge: .trailing)
                    )
                ) // Group
            }
            else if (!game.isGameOver)
            {
                Group
                {
                    CodeWordView(
                          codeWordData: game.currentGuess
                        , selection   : $selection.animation(.bouncy)
                        , letterTapped:
                        {
                            letterIndex in
                            
                            selection = letterIndex
                        }
                    )
                    .padding(.horizontal, 10)
                    
                    
                    Button(
                          action: onSubmitButtonTapped
                        , label:
                        {
                            HStack
                            {
                                Image(systemName: "paperplane.circle")
                                Text("Guess")
                            }
                            .frame(
                                // inside custom Button.Label to force width fullscreen
                                maxWidth: .infinity
                            )
                        }
                    )
                    .disabled(
                        //
                        // Note: NOT part of model due to dependency on UIKit
                        //       by class UITextChecker
                        // !self.game.canSubmitCurrentGuess
                        //
                        !_wordValidator.isAWord(self.game.currentGuess.rawWord)
                    )
                    .buttonStyle(.borderedProminent)
                    .frame(
                          minWidth: 200
                        , maxWidth: 400
                        , minHeight: 60
                    )
                    .padding(.horizontal, 10)
                    
                    
                    Divider()
                }
                .opacity(_isRestarting && game.isGameOver ? 0 : 1)
                .transition(
                    .asymmetric(
                          insertion: .move(edge: .leading)
                        , removal  : .move(edge: .trailing)
                    )
                ) // Group
            } // if
            
            //
            // TODO: 1. remove legacy impl with ScrollView
            //       (
            //        keeping just in case for future requirements,
            //        easier this way than recover from git history
            //       )
            // TODO: 2. [x] checked: animations look fine with List
            //
            ScrollView
            {
                ForEach(game.attemptHistory.indices.reversed(), id: \.self)
                {
                    attemptIndex in
                    
                    CodeWordView(
                        codeWordData: game.attemptHistory[attemptIndex]
                    )
                    .padding(.horizontal, 10)
                    .transition(
                        .asymmetric(
                              insertion: .move(edge: .top)
                            , removal  : .move(edge: .trailing)
                        )
                    )
                    
                } // ForEach
            } // ScrollView
            
            //
            // ScrollView over List for faster iPad fix
            // TODO: make List work properly with iPad
            //
//            List(game.attemptHistory.reversed())
//            {
//                singleAttempt in
//                
//                CodeWordView(
//                    codeWordData: singleAttempt
//                )
//            }
//            .listStyle(.plain)
            
            
            if !self.game.isGameOver
            {
                GameKeyboardView(
                    letterTapped:
                        {
                            pressedLetter in
                            
                            // TODO: handle inputs
                            self.game.enterLetter(
                                pressedLetter
                                , atIndex: self.selection
                            )
                            selection = (selection + 1) % game.wordLength
                        }
                    , backspaceTapped:
                        {
                            self.game.backspace(atIndex: self.selection)
                            selection = ((selection - 1) + game.wordLength) % game.wordLength
                        }
                )
                //                .background(in: Rectangle())
                //                .backgroundStyle(.cyan)
                .padding()
                .transition(.offset(x: 0, y: 200))
            }
            
        } // VStack
        .navigationBarBackButtonHidden(
            // [workaround] custom back button to avoid unwanted popover
            // https://stackoverflow.com/questions/56571349/custom-back-button-for-navigationviews-navigation-bar-in-swiftui
            //
            true
        )
        .toolbar
        {
            ToolbarItem(placement: .topBarLeading)
            {
                Button(action:
                {
                    dismiss()
                })
                {
                    Label("Back", systemImage: "chevron.backward")
                }
            }
        }
        
    } // body
    
    // MARK: - user input event handlers
    private func onRestartButtonTapped() -> Void
    {
        withAnimation(.restart)
        {
            _isRestarting = game.isGameOver
        }
        completion:
        {
            withAnimation(.restart)
            {
                game.restartGame()
                _isRestarting = false
            }
        }
    }
    
    private func onSubmitButtonTapped() -> Void
    {
        withAnimation
        {
            game.submitCurrentGuess()
            selection = 0
        }
    }
}

#Preview(traits: .swiftData)
{
    @Previewable @State var game =
        NewGameBuilder.gameForRandomLength(from: Words.shared)
    
    NavigationStack
    {
        GuessWordsGameView(game: game)
    }
}
