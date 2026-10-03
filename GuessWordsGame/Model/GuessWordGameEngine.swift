//
//  GuessWordGameEngine.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import Foundation


public struct GuessWordGameEngine
{
    public private(set) var masterCodeWord: CodeWord
    public private(set) var currentGuess  : CodeWord
    public private(set) var attemptHistory: Array<CodeWord>
    
    mutating
    public func restartGame()
    {
        let other = NewGameBuilder.gameForRandomLength(from: Words.shared)
        self.masterCodeWord = other.masterCodeWord
    }
    
    mutating
    public func submitCurrentGuess()
    {
        
    }
    
} // struct
