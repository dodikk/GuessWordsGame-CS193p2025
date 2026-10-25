//
//  NewGameBuilder.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import Foundation


public struct NewGameBuilder
{
    private static let _defaultWord = "HELLO"
    
    private init()
    {
        // IDLE: static methods only
    }
    
//    public static func defaultNewGame() -> GuessWordGameEngine
//    {
//        let result = newGameFor(masterWord: _defaultWord)
//        return result
//    }
    
//    public static func newGameFor(
//        masterWord masterPlainText: String
//    ) -> GuessWordGameEngine
//    {
//        let storedMasterCode = CodeWordEntity(
//              rawCodeKind: CodeWord.Kind.master(isHidden: true).description
//            , wordText   : masterPlainText
//            , timestampLastEdited: .now
//        )
//        
//        let storedEmotyGuess = CodeWordEntity(
//            rawCodeKind: CodeWord.Kind.guess.description
//          , wordText   : StringUtils.buildGuessWordFor(masterWord: masterPlainText)
//          , timestampLastEdited: .now
//      )
//        
//        let storedGame = GameEntity(
//              masterCodeWord       : storedMasterCode
//            , currentGuessWord     : storedEmotyGuess
//            , attemptHistory       : []
//            , isGameOver           : false
//            , timestampLastPlayedAt: .now
//        )
//        
//        let result = GuessWordGameEngine(gameOnDisk: storedGame)
//        return result
//    }
    
//    public static func gameForRandomWord(
//          from     words : Words
//        , ofLength length: Int
//    ) -> GuessWordGameEngine
//    {
//        let maybeRandomWord = words.random(length: length)
//        
//        guard let randomWord = maybeRandomWord
//        else
//        {
//            // not loaded yet, ignoring length
//            return defaultNewGame()
//        }
//        
//        let result = newGameFor(masterWord: randomWord)
//        return result
//    }
    
//    public static func gameForRandomLength(
//        from words : Words
//    ) -> GuessWordGameEngine
//    {
//        let wantedWordLength = Int.random(in: GameSizeRanges.itemsCountRange)
//        let result = gameForRandomWord(
//              from    : words
//            , ofLength: wantedWordLength
//        )
//        
//        // cheat
//        print("[cheat] master code word: \(result.masterCodeWord.rawWord)")
//        
//        return result
//    }
    
    public static func generateTextOfRandomLength(
        from words : Words
    ) -> String
    {
        let wantedWordLength = Int.random(in: GameSizeRanges.itemsCountRange)
        let mayberResult = words.random(length: wantedWordLength)
        
        let result = mayberResult ?? _defaultWord
        return result
    }
} // struct


