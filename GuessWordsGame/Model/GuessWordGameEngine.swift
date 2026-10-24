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
    // MARK: - stored data
    public private(set) var gameOnDisk: GameEntity
    
    public let dataActorBackground: CodeWordEditActor
    public let dataActorMain      : CodeWordEditActor
    
    public var masterCodeWord: CodeWord
    {
        CodeWord(
              wordOnDisk         : gameOnDisk.masterCodeWord
            , dataActorBackground: self.dataActorBackground
            , dataActorMain      : self.dataActorMain
        )
    }

    public var attemptHistory: Array<CodeWord>
    {
        // TODO: use @Query instead of in-memory sorting
        //
        gameOnDisk.attemptHistory
            .sorted { $0.timestampLastEdited > $1.timestampLastEdited }
            .map
            {
                CodeWord(
                      wordOnDisk         : $0
                    , dataActorBackground: self.dataActorBackground
                    , dataActorMain      : self.dataActorMain
                )
            }
    }
    
    public private(set) var isGameOver: Bool
    {
        get
        {
            gameOnDisk.isGameOver
        }
        set
        {
            gameOnDisk.isGameOver = newValue
        }
    }
    
    // T4-3. The games in the List must be sorted with the most-recently-played game
    public private(set) var timestampLastPlayedAt: Date
    {
        get
        {
            gameOnDisk.timestampLastPlayedAt
        }
        set
        {
            gameOnDisk.timestampLastPlayedAt = newValue
        }
    }


    // MARK: - not stored temporary data
    
    // Note persisted by design, losing this info does not matter
    //
    public var currentGuess: CodeWord
    {
        CodeWord(
              wordOnDisk         : gameOnDisk.currentGuessWord
            , dataActorBackground: self.dataActorBackground
            , dataActorMain      : self.dataActorMain
        )
    }
    
    
    
    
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
//            let emptyHiddenWord = NewGameBuilder.buildEmptyGuessForMasterCodeWord(masterCodeWord)
//            emptyHiddenWord.kind = .master(isHidden: true)
//            return emptyHiddenWord
            //
            return nil
        }
        
        return attemptHistory.first
    }
    
    // T4-6. The List of games should also show
    // the number of attempts
    // that have been tried (so far)
    // for each game.
    //
    public var numberOfAttempts: Int
    {
        self.gameOnDisk.attemptHistory.count
    }
    
    public init(
          gameOnDisk         : GameEntity
        , dataActorBackground: CodeWordEditActor
        , dataActorMain      : CodeWordEditActor
    )
    {
        self.gameOnDisk          = gameOnDisk
        self.dataActorBackground = dataActorBackground
        self.dataActorMain       = dataActorMain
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
        // TODO: CodeWodEditActor.setMasterWordForGame()
        
        gameOnDisk.masterCodeWord.wordText = rawWord
        gameOnDisk.currentGuessWord.wordText =
            StringUtils.buildGuessWordFor(masterWord: rawWord)
        gameOnDisk.isGameOver = false
        gameOnDisk.attemptHistory = []
        gameOnDisk.timestampLastPlayedAt = Date.now
    }
    
    public func restartGame()
    {
        let txtMasterWord = NewGameBuilder.generateTextOfRandomLength(from: Words.shared)
        self.setMasterWord(txtMasterWord)
    }
    
    public func enterLetter(
        _       pressedLetter: String,
        atIndex selection    : Int
    )
    async
    throws
    {
        guard (0..<wordLength).contains(selection)
        else
        {
            // TODO: maybe more error handling here
            return
        }
        
        try await self.currentGuess.setLetter(pressedLetter, atIndex: selection)
    }
    
    public func backspace(
        atIndex selection: Int
    )
    async
    throws
    {
        guard (0..<wordLength).contains(selection)
        else
        {
            // TODO: maybe more error handling here
            return
        }
        
        try await self.currentGuess.removeLetter(atIndex: selection)
    }
    
    public func submitCurrentGuess()
    {
        // TODO: CodeWordEditActor.submitCurrentGuessForGame()
        //
        
        self.timestampLastPlayedAt = .now
        
        let matchedLetterHints = GameUtils.compareWords(
              guess : self.currentGuess
            , master: self.masterCodeWord
        )
        
        let matchAsGuess = CodeWordEntity(
            rawCodeKind: CodeWord.Kind.attempt(matches: matchedLetterHints).description
          , wordText: self.currentGuess.rawWord
          , timestampLastEdited: .now
        )
        gameOnDisk.attemptHistory.append(matchAsGuess)
        
        
        gameOnDisk.currentGuessWord.wordText =
            StringUtils.buildGuessWordFor(masterWord: masterCodeWord.rawWord)
        
        
        let isGameOver = self.wordLength == (matchedLetterHints.count { $0 == .exact })
        self.isGameOver = isGameOver
        if (isGameOver)
        {
            self.masterCodeWord.revealMasterCodeWord()
        }
    }
} // struct

extension GuessWordGameEngine: Identifiable, Hashable
{
    public static func == (
          lhs: borrowing GuessWordGameEngine
        , rhs: borrowing GuessWordGameEngine
    ) -> Bool
    {
        lhs.gameOnDisk == rhs.gameOnDisk
    }
    
    public func hash(into hasher: inout Hasher)
    {
        hasher.combine("class GuessWordGameEngine wrapper of GameEntity")
        hasher.combine(self.gameOnDisk.id)
    }
}
