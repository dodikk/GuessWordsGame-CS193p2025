//
//  GuessWordGameEngine.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import Foundation


//
// T4-12: Your Model must utilize an @Observable class
//
@Observable
public class GuessWordGameEngine
{
    public private(set) var masterCodeWord: CodeWord
    public private(set) var currentGuess  : CodeWord
    public private(set) var attemptHistory: Array<CodeWord>
    public private(set) var isGameOver = false
    
    public init(
          masterCodeWord: CodeWord
        , currentGuess  : CodeWord
        , attemptHistory: Array<CodeWord> = []
        , isGameOver    : Bool            = false
    )
    {
        self.masterCodeWord = masterCodeWord
        self.currentGuess   = currentGuess
        self.attemptHistory = attemptHistory
        self.isGameOver     = isGameOver
    }
    
    public convenience init(masterCodeWord: CodeWord)
    {
        let emptyMasterCode = NewGameBuilder.buildEmptyGuessForMasterCodeWord(masterCodeWord)
        
        self.init(
              masterCodeWord: masterCodeWord
            , currentGuess  : emptyMasterCode
            , attemptHistory: []
            , isGameOver    : false
        )
    }
    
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
    
    public func restartGame()
    {
        let other = NewGameBuilder.gameForRandomLength(from: Words.shared)
        self.masterCodeWord = other.masterCodeWord
        self.currentGuess = other.currentGuess
        self.isGameOver = false
        self.attemptHistory = []
    }
    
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
    
    private static func compareWords(
          guess: CodeWord
        , master: CodeWord
    ) -> Array<Match>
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
