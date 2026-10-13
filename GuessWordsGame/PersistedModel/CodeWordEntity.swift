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
    public var rawCodeKind : String         = ""
    public var letterDigits: Array<String?> = []
    
    
    // MARK: - init
    public init()
    {
    }
    
} // class CodeWordEntity
