//
//  CodeWord.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import Foundation
import SwiftData

public class CodeWord
{
    // MARK: - fields
    public private(set) var wordOnDisk: CodeWordEntity

    private let gameId: PersistentIdentifier
    
    // MARK: - init
    public init(
          wordOnDisk: CodeWordEntity
        , gameId    : PersistentIdentifier
    )
    {
        self.wordOnDisk = wordOnDisk
        self.gameId     = gameId
    }

//    public init(
//          word: String
//        , kind: Kind
//    )
//    {
//        self.wordOnDisk = CodeWordEntity(
//            rawCodeKind        : kind.description
//          , wordText           : word
//          , timestampLastEdited: .now
//        )
//    }
    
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
    public func setLetter(
          _       letter: String
        , atIndex index : Int
    )
    async
    throws
    {
        let dataActorBackground = CodeWordEditActor(
            modelContainer: DataActorFactory.shared.sharedModelContainer
        )
        
        try await dataActorBackground.setLetterInWord(
              id     : self.wordOnDisk.persistentModelID
            , gameId : self.gameId
            , letter : letter
            , atIndex: index
            , oldText: self.wordOnDisk.wordText
        )
    }
    
    public func removeLetter(
        atIndex index: Int
    )
    async
    throws
    {        
        guard (0..<letterDigits.count).contains(index)
        else
        {
            // TODO: maybe more error handling here
            return
        }
    
        let dataActorBackground = CodeWordEditActor(
            modelContainer: DataActorFactory.shared.sharedModelContainer
        )
        
        try await dataActorBackground.removeLetterInWord(
              id: self.wordOnDisk.persistentModelID
            , gameId : self.gameId
            , atIndex: index
            , oldText: self.wordOnDisk.wordText
        )
    }
    
    public func revealMasterCodeWord() async throws
    {
        let dataActorBackground = CodeWordEditActor(
            modelContainer: DataActorFactory.shared.sharedModelContainer
        )
        
        try await dataActorBackground.revealMasterCodeWord(id: wordOnDisk.id)
    }
} // class CodeWord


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
} // extension
