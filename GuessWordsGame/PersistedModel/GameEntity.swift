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
    
    @Relationship(deleteRule: .cascade, inverse: \CodeWordEntity.game)
    public var attemptHistory: Array<CodeWordEntity> = []
    
    public var isGameOver: Bool = false
    public var timestampLastPlayedAt: Date = Date.now
    
    public var latestFirstAttemptsHistory: Array<CodeWordEntity>
    {
        attemptHistory.sorted { $0.timestampLastEdited > $1.timestampLastEdited }
    }
    
    // MARK: - init
    public init(
          masterCodeWord       : CodeWordEntity
        , attemptHistory       : Array<CodeWordEntity> = []
        , isGameOver           : Bool                  = false
        , timestampLastPlayedAt: Date                  = .now
    )
    {
        self.masterCodeWord        = masterCodeWord
        self.attemptHistory        = attemptHistory
        self.isGameOver            = isGameOver
        self.timestampLastPlayedAt = timestampLastPlayedAt
    }

    public init()
    {
    }
    
} // class GameEntity

