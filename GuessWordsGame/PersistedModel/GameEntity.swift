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
        // TODO: inject CodeWord.Kind.master()
    )
    
    @Relationship(deleteRule: .cascade)
    public var currentGuess: CodeWordEntity = CodeWordEntity(
        // TODO: inject CodeWord.Kind.guess()
    )
    
    @Relationship(deleteRule: .cascade, inverse: \CodeWordEntity.game)
    public var attemptHistory: Array<CodeWordEntity> = []
    
    @Relationship(deleteRule: .cascade)
    public var isGameOver: Bool = false
    
    
    // MARK: - init
    public init()
    {
    }
    
} // class GameEntity

