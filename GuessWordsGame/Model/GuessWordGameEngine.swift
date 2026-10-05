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
    public private(set) var isGameOver = false
    
    public var wordLength: Int
    {
        masterCodeWord.letterDigits.count
    }
    
    /// All codes (the master code and all attempts) must be valid words in the
    /// English language
    /// 
    public var canSubmitCurrentGuess: Bool
    {
        guard currentGuess.hasAllDigits
        else
        {
            return false
        }
        
        let result =
               currentGuess.rawWord == "HELLO"
            || Words.shared.contains(currentGuess.rawWord)
        
        return result
    }
    
    mutating
    public func restartGame()
    {
        let other = NewGameBuilder.gameForRandomLength(from: Words.shared)
        self.masterCodeWord = other.masterCodeWord
        self.currentGuess = other.currentGuess
        self.isGameOver = false
        self.attemptHistory = []
    }
    
    mutating
    public func enterLetter(
        _       pressedLetter: String,
        atIndex selection    : Int
    )
    {
        guard (0..<wordLength).contains(selection)
        else
        {
            // TODO: maybe more error handling here
            return
        }
        
        self.currentGuess.setLetter(pressedLetter, atIndex: selection)
    }
    
    mutating
    public func backspace(atIndex selection: Int)
    {
        guard (0..<wordLength).contains(selection)
        else
        {
            // TODO: maybe more error handling here
            return
        }
        
        self.currentGuess.removeLetter(atIndex: selection)
    }
    
    mutating
    public func submitCurrentGuess()
    {
        let matchedLetterHints = GuessWordGameEngine.compareWords(
              guess: self.currentGuess
            , master: self.masterCodeWord
        )
        
        let matchAsGuess = CodeWord(
              letterDigits: self.currentGuess.letterDigits
            , kind: .attempt(matches: matchedLetterHints)
        )
        
        self.attemptHistory.append(matchAsGuess)
        self.currentGuess =
            NewGameBuilder.buildEmptyGuessForMasterCodeWord(self.masterCodeWord)
        
        
        let isGameOver = self.wordLength == (matchedLetterHints.count { $0 == .exact })
        self.isGameOver = isGameOver
        if (isGameOver)
        {
            self.masterCodeWord.revealMasterCodeWord()
        }
    }
    
    private static func compareWords(guess: CodeWord, master: CodeWord) -> Array<Match>
    {
        let matchedLetterHints = guess.letterDigits.indices.map
        {
            letterIndex in
            
            // assuming already upper-cased for both
            let masterLetter = master.letterDigits[letterIndex]
            let guessLetter  = guess .letterDigits[letterIndex]
            
            let isExactMatch = masterLetter == guessLetter
            let isGuessLetterExists = master.letterDigits.contains(guessLetter)
            
            if (isExactMatch)
            {
                return Match.exact
            }
            else if (isGuessLetterExists)
            {
                return Match.inexact
            }
            else
            {
                return Match.nomatch
            }
        } // map
        
        return matchedLetterHints
    }
} // struct
