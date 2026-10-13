//
//  GameEntity.swift
//  GuessWordsGame
//
//  Created by dodd on 13.10.2026.
//

import Foundation
import SwiftData


@Model
public final class GameEntity
{
    @Relationship(deleteRule: .cascade)
    public var masterCodeWord: CodeWordEntity =
    CodeWordEntity(
        rawCodeKind: CodeWord.Kind.master(isHidden: true).description
    )
    
    @Relationship(deleteRule: .cascade)
    public var currentGuess: CodeWordEntity = CodeWordEntity(
        rawCodeKind: CodeWord.Kind.guess.description
    )
    
    @Relationship(deleteRule: .cascade, inverse: \CodeWordEntity.game)
    public var attemptHistory: Array<CodeWordEntity> = []
    
    @Relationship(deleteRule: .cascade)
    public var isGameOver: Bool = false
    
    
    // MARK: - init
    public init(
          masterCodeWord: CodeWordEntity
        , currentGuess  : CodeWordEntity
        , attemptHistory: Array<CodeWordEntity>
        , isGameOver    : Bool
    )
    {
        
        self.masterCodeWord = masterCodeWord
        self.currentGuess   = currentGuess
        self.attemptHistory = attemptHistory
        self.isGameOver     = isGameOver
    }

    public init()
    {
    }
    
} // class GameEntity

