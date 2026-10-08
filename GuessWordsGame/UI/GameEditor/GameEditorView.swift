//
//  GameEditorView.swift
//  GuessWordsGame
//
//  Created by dodd on 08.10.2026.
//

import SwiftUI

struct GameEditorView: View
{
    // @Bindable
    public let game: GuessWordGameEngine

    @State
    private var rawMasterWord: String = ""
    // TODO: forward this input to |self.game| object
    
    var body: some View
    {
        Form
        {
            TextField("Hidden word to guess:", text: $rawMasterWord)
        }
    }
}

#Preview
{
    @Previewable
    var game = GuessWordGameEngine(masterCodeWord: NewGameBuilder.wordFromString("HELLO"))
    
    GameEditorView(game: game)
}
