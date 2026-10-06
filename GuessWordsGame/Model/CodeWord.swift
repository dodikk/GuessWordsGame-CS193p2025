//
//  CodeWord.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import Foundation


public struct CodeWord
{
    public enum Kind: Equatable
    {
        case master(isHidden: Bool)
        case guess
        case attempt(matches: [Match])
        case unknown
    }
    
    public private(set) var letterDigits: Array<String?>
    public private(set) var kind: Kind
    
    
    public var rawWord: String
    {
        let result =
            letterDigits
                .flatMap
                {
                    guard let validLetter = $0
                    else
                    {
                        return [] as Array<String>
                    }
                    
                    return [validLetter]
                }
                .joined(separator: "")
                .uppercased()
        
        return result
    }
    
    public var hasAllDigits: Bool
    {
        return !letterDigits.contains(Optional<String>.none)
    }
    
    public var isMasterCode: Bool
    {
        switch kind
        {
        case .master:
            return true
            
        default:
            return false
        }
    }
    
    public var isHidden: Bool
    {
        switch kind
        {
        case .master(let isHidden):
            return isHidden
            
        default:
            return false
        }
    }
    
    mutating
    public func setLetter(_ letter: String, atIndex index: Int)
    {
        guard (0..<letterDigits.count).contains(index)
        else
        {
            // TODO: maybe more error handling here
            return
        }
        
        self.letterDigits[index] = letter
    }
    
    mutating
    public func removeLetter(atIndex index: Int)
    {
        guard (0..<letterDigits.count).contains(index)
        else
        {
            // TODO: maybe more error handling here
            return
        }
        
        self.letterDigits[index] = Optional<String>.none
    }
    
    mutating
    public func revealMasterCodeWord()
    {
        switch self.kind
        {
        case .master:
            self.kind = .master(isHidden: false)
            
        default:
            return
        }
    }
}


extension CodeWord: Identifiable
{
    public var id: String
    {
        return self.rawWord
    }
}
