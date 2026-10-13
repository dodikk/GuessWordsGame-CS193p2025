//
//  CodeWordEntity.swift
//  GuessWordsGame
//
//  Created by dodd on 13.10.2026.
//

import Foundation
import SwiftData

@Model
public final class CodeWordEntity
{
    // MARK: foreign key, reverse relationship
    public var game: GameEntity? = nil
    
    // MARK: - fields
    public var rawCodeKind: String = CodeWord.Kind.unknown.description
    public var wordText   : String = "" // spaces for omitted letters (might happen during guessing)
    
    
    // MARK: - init
    public init(
          game       : GameEntity? = nil
        , rawCodeKind: String      = CodeWord.Kind.unknown.description
        , wordText   : String      = ""
    )
    {
        self.game         = game
        self.rawCodeKind  = rawCodeKind
        self.wordText     = wordText
    }
    
    public init()
    {
    }
    
} // class CodeWordEntity
