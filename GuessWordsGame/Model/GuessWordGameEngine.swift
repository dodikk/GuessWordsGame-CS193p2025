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
    
    // T4-3. The games in the List must be sorted with the most-recently-played game
    public private(set) var timestampLastPlayedAt: Date
    
    // T4-4. The List of games should show the last word attempted in each game
    // along with its proper peg-matching indication,
    // ideally looking exactly
    // like that attempt looked
    // when the game was being played.
    //
    public var lastAttemptedWord: CodeWord?
    {
        guard !attemptHistory.isEmpty
        else
        {
            // T4-5. Games in the List
            // that have no attempts yet (newly created games)
            // should show blank or “redacted” pegs
            // or something similar
            // to indicate that no attempts have been made yet.
            //
            var emptyHiddenWord = NewGameBuilder.buildEmptyGuessForMasterCodeWord(masterCodeWord)
            emptyHiddenWord.kind = .master(isHidden: true)
            
            return emptyHiddenWord
        }
        
        return attemptHistory.last
    }
    
    // T4-6. The List of games should also show
    // the number of attempts
    // that have been tried (so far)
    // for each game.
    //
    public private(set) var numberOfAttempts: Int = 0
    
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
        self.timestampLastPlayedAt = .now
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
    
    public func setMasterWord(_ rawWord: String)
    {
        let wrappedWord = NewGameBuilder.wordFromString(rawWord)
        let other = NewGameBuilder.fromMasterWord(masterCodeWord: wrappedWord)
        
        self.masterCodeWord = other.masterCodeWord
        self.currentGuess   = other.currentGuess
        self.isGameOver     = false
        self.attemptHistory = []
        self.timestampLastPlayedAt = Date.now
    }
    
    public func restartGame()
    {
        let other = NewGameBuilder.gameForRandomLength(from: Words.shared)
        self.masterCodeWord = other.masterCodeWord
        self.currentGuess   = other.currentGuess
        self.isGameOver     = false
        self.attemptHistory = []
        self.timestampLastPlayedAt = Date.now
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
        self.timestampLastPlayedAt = .now
        self.numberOfAttempts = self.numberOfAttempts + 1
        
        let matchedLetterHints = GuessWordGameEngine.compareWords(
              guess : self.currentGuess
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
          guess : CodeWord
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

extension GuessWordGameEngine: Identifiable, Hashable
{
    public static func == (
          lhs: borrowing GuessWordGameEngine
        , rhs: borrowing GuessWordGameEngine
    ) -> Bool
    {
        lhs.id == rhs.id
    }
    
    public func hash(into hasher: inout Hasher)
    {
        hasher.combine(self.id)
    }
}
