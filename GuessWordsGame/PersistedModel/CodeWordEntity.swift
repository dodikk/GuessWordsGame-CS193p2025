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
    public var rawCodeKind : String         = CodeWord.Kind.unknown.description
    public var letterDigits: Array<String?> = []
    
    
    // MARK: - init
    public init(
          game       : GameEntity?    = nil
        , rawCodeKind: String         = CodeWord.Kind.unknown.description
        , etterDigits: Array<String?> = []
    )
    {
        self.game         = game
        self.rawCodeKind  = rawCodeKind
        self.letterDigits = letterDigits
    }
    
    public init()
    {
    }
    
} // class CodeWordEntity
