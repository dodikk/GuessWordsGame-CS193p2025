//
//  CodeWord.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import Foundation


public class CodeWord
{
    public let dataActorBackground: CodeWordEditActor
    public let dataActorMain      : CodeWordEditActor
    
    // MARK: - fields
    public private(set) var wordOnDisk: CodeWordEntity

    
    // MARK: - init
    public init(
          wordOnDisk         : CodeWordEntity
        , dataActorBackground: CodeWordEditActor
        , dataActorMain      : CodeWordEditActor
        
    )
    {
        self.wordOnDisk          = wordOnDisk
        self.dataActorBackground = dataActorBackground
        self.dataActorMain       = dataActorMain
    }
    
    public init(
          word: String
        , kind: Kind
        , dataActorBackground: CodeWordEditActor
        , dataActorMain      : CodeWordEditActor
    )
    {
        self.wordOnDisk = CodeWordEntity(
            rawCodeKind        : kind.description
          , wordText           : word
          , timestampLastEdited: .now
        )
        
        self.dataActorBackground = dataActorBackground
        self.dataActorMain       = dataActorMain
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
        // TODO: CodeWordEditActor.setLetteerInWord()
        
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
        // TODO: CodeWordEditActor.removeLetterInWord
        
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
        // TODO: CodeWordEditActor.revealMasterCodeWord()
        
        switch self.kind
        {
        case .master:
            self.kind = .master(isHidden: false)
            
        default:
            return
        }
    }
    
}


extension CodeWord: Identifiable, Hashable
{
    public static func == (
          lhs: borrowing CodeWord
        , rhs: borrowing CodeWord
    ) -> Bool
    {
        // compare SwiftData entities by ref should be fine by now
        //
        lhs.wordOnDisk == rhs.wordOnDisk
    }
    
    public var id: String
    {
        return self.rawWord
    }
    
    public func hash(into hasher: inout Hasher)
    {
        hasher.combine("class CodeWord wrapper of CodeWordEntity")
        hasher.combine(self.wordOnDisk.id)
    }
}
