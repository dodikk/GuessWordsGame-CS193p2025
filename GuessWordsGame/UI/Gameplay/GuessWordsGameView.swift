//
//  GuessWordsGameView.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import SwiftUI
import SwiftData


public struct GuessWordsGameView: View
{
//    // MARK: Data In
//    @Environment(\.words) var words
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) var modelContext
        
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
    public var body: some View
    {
        VStack(alignment: .center)
        {
            Group
            {
                CodeWordView(wordId: game.masterCodeWord.wordOnDisk.wordId)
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
                          wordId      : game.currentGuess.wordOnDisk.wordId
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
                ForEach(game.attemptHistory, id: \.rawWord)
                {
                    singleAttempt in
                    
                    CodeWordView(
                        wordId: singleAttempt.wordOnDisk.wordId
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
                            
                            Task
                            {
                                @MainActor in
                                
                                do
                                {
                                    try await self.game.enterLetter(
                                        pressedLetter
                                        , atIndex: self.selection
                                    )
                                    selection = (selection + 1) % game.wordLength
                                }
                                catch
                                {
                                    // TODO: maybe show UI alert later
                                    print("[error] [swiftdata] game.enterLetter() \(error)")
                                }
                            }
                        }
                    , backspaceTapped:
                        {
                            Task
                            {
                                @MainActor in
                                
                                do
                                {
                                    try await self.game.backspace(atIndex: self.selection)
                                    selection = ((selection - 1) + game.wordLength) % game.wordLength
                                }
                                catch
                                {
                                    // TODO: maybe show UI alert later
                                    print("[error] [swiftdata] game.backspace() \(error)")
                                }
                            }
                        }
                )
                //                .background(in: Rectangle())
                //                .backgroundStyle(.cyan)
                .padding()
                .transition(.offset(x: 0, y: 200))
            }
            
        } // VStack
//        .navigationBarBackButtonHidden(
//            // [workaround] custom back button to avoid unwanted popover
//            // https://stackoverflow.com/questions/56571349/custom-back-button-for-navigationviews-navigation-bar-in-swiftui
//            //
//            true
//        )
//        .toolbar
//        {
//            ToolbarItem(placement: .topBarLeading)
//            {
//                Button(action:
//                {
//                    dismiss()
//                })
//                {
//                    Label("Back", systemImage: "chevron.backward")
//                }
//            }
//        }
        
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
            defer
            {
                Task
                {
                    @MainActor in
                    
                    do
                    {
                        try await game.restartGame()
                    }
                    catch
                    {
                        print("[error] [SwiftUI] game.restartGame() \(error)")
                    }
                }
            }
            
            withAnimation(.restart)
            {
                _isRestarting = false
            }
        }
    }
    
    private func onSubmitButtonTapped() -> Void
    {
        // withAnimation
        
        Task
        {
            @MainActor in
            
            do
            {
                try await game.submitCurrentGuess()
                selection = 0
            }
            catch
            {
                print("[error] [SwiftData] game.submitCurrentGuess() \(error)")
            }
         } // Task
    } // onSubmitButtonTapped()
    
} // struct GuessWordsGameView

//#Preview(traits: .swiftData)
//{
//    @Previewable let game = NewGameBuilder.gameForRandomLength(from: Words.shared)
//
//    NavigationStack
//    {
//        GuessWordsGameView(game: game)
//    }
//}
