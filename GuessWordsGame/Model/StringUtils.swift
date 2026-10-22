//
//  StringUtils.swift
//  GuessWordsGame
//
//  Created by dodd on 14.10.2026.
//

import Foundation

public struct StringUtils
{
    private init()
    {
        // IDLE: only static methods allowed
    }
    
    nonisolated
    public static func buildGuessWordFor(masterWord: String) -> String
    {
        String(repeating: " ", count: masterWord.count)
    }
    
    nonisolated
    public static func stringToLetterDigits(
        _ text: String
    ) -> Array<String?>
    {
        let result = text.map
        {
            singleChar in

            let result = singleChar.isWhitespace
                ? nil
                : String(singleChar)
            
            return result
        }
        
        return result
    }
    
    nonisolated
    public static func buildWordFromArray(
        _ letterDigits: Array<String?>
    ) -> String
    {
        let result = letterDigits
            .flatMap
            {
                guard let validLetter = $0
                else
                {
                    return [" "] as Array<String>
                }

                return [validLetter]
            }
            .joined(separator: "")
            .uppercased()
        
        return result
    }
    
    nonisolated
    public static func relpaceSingleCharacter(
          in   text  : String
        , at   index : Int
        , with letter: String
    ) -> String
    {
        var digits = stringToLetterDigits(text)
        digits[index] = letter
        
        let result = StringUtils.buildWordFromArray(digits)
        return result
    }
}
