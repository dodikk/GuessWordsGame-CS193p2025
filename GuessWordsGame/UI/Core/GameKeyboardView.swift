//
//  GameKeyboardView.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import SwiftUI

public typealias fLetterTapped = (String) -> Void
public typealias fBackspaceTapped = () -> Void

public struct GameKeyboardView: View
{
    public let letterTapped: fLetterTapped
    public let backspaceTapped: fBackspaceTapped
    
    private static let _topLettersRow    = ["Q", "W", "E", "R", "T", "Y", "U", "I", "<"]
    private static let _midLettersRow    = ["A", "S", "D", "F", "G", "H", "J", "K", "L"]
    private static let _bottomLettersRow = ["Z", "X", "C", "V", "B", "N", "M", "O", "P"]
    
    private let _letterRows = [_topLettersRow, _midLettersRow, _bottomLettersRow]
    
    public init(
          letterTapped   : @escaping fLetterTapped    = { _ in /*IDLE*/ }
        , backspaceTapped: @escaping fBackspaceTapped = {      /*IDLE*/ }
    )
    {
        self.letterTapped    = letterTapped
        self.backspaceTapped = backspaceTapped
    }
    
    public var body: some View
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
                            if GameKeyboardView.isBackspaceKey(singleLetter)
                            {
                                backspaceTapped()
                            }
                            else
                            {
                                letterTapped(singleLetter)
                            }
                        }
                        label:
                        {
                            LetterView(
                                  symbol: singleLetter
                                , hideBorderOfEmpty: true
                                , disableWhenEmpty : true
                            )
                        } // Button.label
                    } // ForEach(letter)
                } // HStack
            } // ForEach(row)
        } // VStack
    } // body
    
    private static func isBackspaceKey(_ singleLetter: String) -> Bool
    {
        guard !singleLetter.isEmpty
        else
        {
            // a reasonable assumption for now
            return true
        }
        
        let result = singleLetter == "<"
        return result
    }
    
    
} // View

//#Preview(traits: .swiftData)
//{
//    GameKeyboardView(
//        letterTapped:
//        {
//            singleLetter in
//            print("[preview] [GameKeyboardView] Key presed: \(singleLetter)")
//        }
//        , backspaceTapped:
//        {
//            print("[preview] [GameKeyboardView] backspace")
//        }
//        
//    ).padding()
//}
