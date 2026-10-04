//
//  NewGameBuilder.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import Foundation


public struct NewGameBuilder
{
    private init()
    {
        // IDLE: static methods only
    } // init
    
    
    public static func stringToDigits(_ str: String) -> Array<String?>
    {
        let result = Array(str.uppercased().map { String($0) })
        return result
    }
    
    public static func wordFromString(_ str: String) -> CodeWord
    {
        let result = CodeWord(
              letterDigits: stringToDigits(str)
            , kind        : .master(isHidden: true)
        )
        
        return result
    }
    
    public static func defaultNewGame() -> GuessWordGameEngine
    {
        let defaultWord = CodeWord(
              letterDigits: ["H", "E", "L", "L", "O"]
            , kind        : .master(isHidden: true)
        );
        
        let guessWord = buildEmptyGuessForMasterCodeWord(defaultWord)
        
        let result = GuessWordGameEngine(
              masterCodeWord: defaultWord
            , currentGuess  : guessWord
            , attemptHistory: []
        );
        
        return result
    }
    
    public static func fromMasterWord(masterCodeWord: CodeWord) -> GuessWordGameEngine
    {
        let guessWord = buildEmptyGuessForMasterCodeWord(masterCodeWord)
        
        let result = GuessWordGameEngine(
              masterCodeWord: masterCodeWord
            , currentGuess  : guessWord
            , attemptHistory: []
        )
        return result
    }
    
    public static func gameForRandomWord(
          from     words : Words
        , ofLength length: Int
    ) -> GuessWordGameEngine
    {
        let maybeRandomWord = words.random(length: length)
        
        guard let randomWord = maybeRandomWord
        else
        {
            // not loaded yet, ignoring length
            return defaultNewGame()
        }
        
        let masterCodeWord = wordFromString(randomWord)
        return fromMasterWord(masterCodeWord: masterCodeWord)
    }
    
    public static func gameForRandomLength(from words : Words) -> GuessWordGameEngine
    {
        let wantedWordLength = Int.random(in: GameSizeRanges.itemsCountRange)
        let result = gameForRandomWord(from: words, ofLength: wantedWordLength)
        
        // cheat
        print("[cheat] master code word: \(result.masterCodeWord.rawWord)")
        
        return result
    }
    
    public static func buildEmptyGuessForMasterCodeWord(
        _ masterCodeWord: CodeWord
    ) -> CodeWord
    {
        let guessEmptyDigits = Array(
              repeating: Optional<String>.none
            , count    : masterCodeWord.letterDigits.count
        )
        
        let guessWord = CodeWord(
              letterDigits: guessEmptyDigits
            , kind        : .guess
        )
        
        return guessWord
    }
    
} // struct


