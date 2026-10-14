//
//  CodeWord.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import Foundation


public class CodeWord
{
    // MARK: - fields
    public private(set) var wordOnDisk: CodeWordEntity

    
    // MARK: - init
    public init(wordOnDisk: CodeWordEntity)
    {
        self.wordOnDisk = wordOnDisk
    }
    
    public init(word: String, kind: Kind)
    {
        self.wordOnDisk = CodeWordEntity(
            game               : nil
          , rawCodeKind        : kind.description
          , wordText           : word
          , timestampLastEdited: .now
        )
    }
    
    // MARK: - readonly
    public var letterDigits: Array<String?>
    {
        StringUtils.stringToLetterDigits(self.rawWord)
    }
    
    public var kind: Kind
    {
        get
        {
            Kind(wordOnDisk.rawCodeKind)
        }
        set
        {
            wordOnDisk.rawCodeKind = newValue.description
        }
    }
    
    public private(set) var rawWord: String
    {
        get
        {
            wordOnDisk.wordText
        }
        set
        {
            wordOnDisk.wordText = newValue
        }
        
//        let result =
//            letterDigits
//                .flatMap
//                {
//                    guard let validLetter = $0
//                    else
//                    {
//                        return [] as Array<String>
//                    }
//                    
//                    return [validLetter]
//                }
//                .joined(separator: "")
//                .uppercased()
//        
//        return result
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
    
    // MARK: - mutating
    public func setLetter(_ letter: String, atIndex index: Int)
    {
        guard (0..<letterDigits.count).contains(index)
        else
        {
            // TODO: maybe more error handling here
            return
        }
    
        self.wordOnDisk.wordText =
            StringUtils.relpaceSingleCharacter(
                  in  : self.wordOnDisk.wordText
                , at  : index
                , with: letter
            )
    }
    
    public func removeLetter(atIndex index: Int)
    {
        guard (0..<letterDigits.count).contains(index)
        else
        {
            // TODO: maybe more error handling here
            return
        }
    
        self.wordOnDisk.wordText =
            StringUtils.relpaceSingleCharacter(
                  in  : self.wordOnDisk.wordText
                , at  : index
                , with: " "
            )
    }
    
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
