//
//  CodeWordEntity.swift
//  GuessWordsGame
//
//  Created by dodd on 13.10.2026.
//

import Foundation
import SwiftData

public typealias TWordId = UUID

@Model
public final class CodeWordEntity
{
    #Unique<CodeWordEntity>([\.wordId])
    public var wordId: TWordId = TWordId()
    
    // MARK: foreign key, reverse relationship
    // TODO: add it back to ctor() when needed
    public var game: GameEntity? = nil
    
    // MARK: - fields
    public var rawCodeKind: String = CodeWord.Kind.unknown.description
    public var wordText   : String = "" // spaces for omitted letters (might happen during guessing)
    public var timestampLastEdited: Date = Date.now
    
    
    // MARK: - init
    public init(
          rawCodeKind        : String = CodeWord.Kind.unknown.description
        , wordText           : String = ""
        , timestampLastEdited: Date   = .now
    )
    {
        self.rawCodeKind         = rawCodeKind
        self.wordText            = wordText
        self.timestampLastEdited = timestampLastEdited
    }
    
    public init()
    {
    }
    
} // class CodeWordEntity
