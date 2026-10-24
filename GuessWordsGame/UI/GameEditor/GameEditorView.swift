//
//  GameEditorView.swift
//  GuessWordsGame
//
//  Created by dodd on 08.10.2026.
//

import SwiftUI

public struct GameEditorView: View
{
    @Environment(\.dismiss) var dismiss
        
    @Bindable
    public private(set) var game: GuessWordGameEngine

    public let onChoose: () -> Void
    
    @State
    private var _wordValidator = UITextChecker()
    
    @State
    private var rawMasterWord: String = ""
    
    @State
    private var isSubmitValidationFailed: Bool = false
    
    @FocusState
    private var isMasterWordInputFocused: Bool
    
    public var body: some View
    {
        NavigationStack
        {
            Form
            {
                TextField("Hidden word to guess:", text: $rawMasterWord)
                    .focused($isMasterWordInputFocused)
                    .autocorrectionDisabled(true)
                    .autocapitalization(.allCharacters)
                    .onAppear
                    {
                        rawMasterWord = game.masterCodeWord.rawWord
                        isMasterWordInputFocused = true
                    }
            } // Form
            .toolbar
            {
                ToolbarItem(placement: .cancellationAction)
                {
                    Button
                    {
                        dismiss()
                    }
                    label:
                    {
                        Text("Cancel")
                    }
                }
                
                ToolbarItem(placement: .confirmationAction)
                {
                    Button
                    {
                        submitGameInputs()
                    }
                    label:
                    {
                        Text("Done")
                    }
                        .alert(
                              "This is not a word"
                            , isPresented: $isSubmitValidationFailed
                        )
                        {
                            Button("OK")
                            {
                                isSubmitValidationFailed = false
                            }
                        }
                        message:
                        {
                            Text("Only atomic english words are allowed. No other languages. No spaces or other special symbols. Please.")
                        }
                    
                }
                
            } // Form.toolbar
        } // NavigationStack
    } // body
    
    private func submitGameInputs()
    {
        let isOkInputs = _wordValidator.isAWord(rawMasterWord)
        guard isOkInputs
        else
        {
            isSubmitValidationFailed = true
            return
        }
        
        // TODO: replace with actor call
        game.setMasterWord(rawMasterWord)
        
        onChoose()
        dismiss()
    }
    
    
} // struct GameEditorView

//#Preview(traits: .swiftData)
//{
//    @Previewable
//    var game = NewGameBuilder.newGameFor(masterWord: "HELLO")
//        
//    GameEditorView(game: game)
//    {
//        print("[preview] game submitted")
//    }
//    .environment(
//       \.buildDataActorBackground
//     , DataActorFactory.shared.getDataActorBuilder()
//    )
//    .environment(
//        \.buildDataActorMain
//     , DataActorFactory.shared.getDataActorBuilderWithMainContext()
//    )
//}
