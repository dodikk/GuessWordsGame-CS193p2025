//
//  GameEntity.swift
//  GuessWordsGame
//
//  Created by dodd on 13.10.2026.
//

import Foundation
import SwiftData

public typealias TGameId = UUID

@Model
public final class GameEntity
{
    #Unique<GameEntity>([\.gameId])
    public var gameId: TGameId = TGameId()
    
    @Relationship(deleteRule: .cascade)
    public var masterCodeWord: CodeWordEntity =
    CodeWordEntity(
        rawCodeKind: CodeWord.Kind.master(isHidden: true).description
    )
    
    @Relationship(deleteRule: .cascade)
    public var currentGuessWord: CodeWordEntity =
    CodeWordEntity(
        rawCodeKind: CodeWord.Kind.guess.description
    )
    
    @Relationship(deleteRule: .cascade, inverse: \CodeWordEntity.game)
    public var attemptHistory: Array<CodeWordEntity> = []
    
    public var isGameOver: Bool = false
    public var timestampLastPlayedAt: Date = Date.now
    
    // MARK: - init
    public init(
          masterCodeWord       : CodeWordEntity
        , currentGuessWord     : CodeWordEntity
        , attemptHistory       : Array<CodeWordEntity> = []
        , isGameOver           : Bool                  = false
        , timestampLastPlayedAt: Date                  = .now
    )
    {
        self.masterCodeWord        = masterCodeWord
        self.currentGuessWord      = currentGuessWord
        self.attemptHistory        = attemptHistory
        self.isGameOver            = isGameOver
        self.timestampLastPlayedAt = timestampLastPlayedAt
    }

    public init()
    {
    }
    
} // class GameEntity

