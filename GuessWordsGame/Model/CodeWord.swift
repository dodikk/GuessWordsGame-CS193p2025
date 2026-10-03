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
    
    public let letterDigits: Array<String?>
    public let kind: Kind
    
    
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
}
