//
//  GameUtils.swift
//  GuessWordsGame
//
//  Created by dodd on 22.10.2026.
//

import Foundation

public struct GameUtils
{
    private init()
    {
        // IDLE: static methods only
    }
    
    // nonisolated
    public static func compareWords(
          guess : CodeWord
        , master: CodeWord
    ) -> Array<Match>
    {
        let guessLetterDigits  = guess.letterDigits
        let masterLetterDigits = master.letterDigits
        
        let result = compareWords(
              guessLetterDigits : guessLetterDigits
            , masterLetterDigits: masterLetterDigits
        )
        
        return result
    }
    
    nonisolated
    public static func compareWords(
          guessLetterDigits : Array<String?>
        , masterLetterDigits: Array<String?>
    ) -> Array<Match>
    {
        let matchedLetterHints = guessLetterDigits.indices.map
        {
            letterIndex in
            
            // assuming already upper-cased for both
            let masterLetter = masterLetterDigits[letterIndex]
            let guessLetter  = guessLetterDigits[letterIndex]
            
            let isExactMatch = masterLetter == guessLetter
            let isGuessLetterExists = masterLetterDigits.contains(guessLetter)
            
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
} // struct GameUtils
