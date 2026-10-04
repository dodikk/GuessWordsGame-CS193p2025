//
//  GameKeyboardView.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import SwiftUI

public typealias fLetterTapped = (String) -> Void

struct GameKeyboardView: View
{
    public let letterTapped: fLetterTapped
    
    private static let _topLettersRow    = ["Q", "W", "E", "R", "T", "Y", "U", "I", "O"]
    private static let _midLettersRow    = ["A", "S", "D", "F", "G", "H", "J", "K", "L"]
    private static let _bottomLettersRow = ["Z", "X", "C", "V", "B", "N", "M", "P", ""]
    
    private let _letterRows = [_topLettersRow, _midLettersRow, _bottomLettersRow]
    
    
    var body: some View
    {
        VStack
        {
            ForEach(_letterRows.indices, id: \.self)
            {
                rowIndex in
                
                HStack
                {
                    ForEach(_letterRows[rowIndex], id: \.self)
                    {
                        singleLetter in
                        
                        Button
                        {
                            letterTapped(singleLetter)
                        }
                        label:
                        {
                            LetterView(
                                symbol: singleLetter
                                , hideBorderOfEmpty: true
                                , disableWhenEmpty : true
                            )
                        } // Button.label
                        .disabled(singleLetter.isEmpty)
                        
                    } // ForEach(letter)
                }
            } // ForEach(row)
        } // VStack
    } // body
} // View

#Preview
{
    GameKeyboardView
    {
        _ in
        // IDLE
    }.padding()
}
