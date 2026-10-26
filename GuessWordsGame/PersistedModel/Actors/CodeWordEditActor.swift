//
//  CodeWordEditActor.swift
//  GuessWordsGame
//
//  Created by dodd on 22.10.2026.
//

import Foundation
import SwiftData
import ModelActorX

@ModelActorX
public actor CodeWordEditActor
{
    // inspired by:
    // https://github.com/fatbobman/SwiftDataConcurrencyDemo/blob/main/SwiftDataConcurrencyDemo/DataProvider/Sources/DataProvider/DataHandler.swift
    //
//    @MainActor
//    public init(
//          modelContainer: ModelContainer
//        , mainActor _   : Bool
//    )
//    {
//        //
//        // workaround for update operations in nested sub-views
//        // feedback to Apple (FB13689240)
//        // https://github.com/fatbobman/SwiftDataConcurrencyDemo/
//        //
//        // In this way, we can ensure
//        // that data update operations
//        // are conducted within a DataHandler instance
//        // that is bound to the mainContext on the main thread,
//        // while other operations continue to be executed on non-main threads.
//        //
//        //
//        let modelContext = modelContainer.mainContext
//        self.modelExecutor  = DefaultSerialModelExecutor(modelContext: modelContext)
//        self.modelContainer = modelContainer
//    }
}

extension CodeWordEditActor
{
    fileprivate func fetchSingleGameById(_ id: TGameId) throws -> GameEntity
    {
        return try modelContext.fetch(
            FetchDescriptor<GameEntity>(
                predicate: #Predicate { $0.gameId == id }
            )
        ).first!
    }
    
    fileprivate func fetchMultipleGameByIds(
        _ multipleIds: Array<TGameId>
    )
    throws
    -> Array<GameEntity>
    {
        return try modelContext.fetch(
            FetchDescriptor<GameEntity>(
                predicate: #Predicate { multipleIds.contains($0.gameId) }
            )
        )
    }
    
    
    // MARK: - GameEntity
    public func setMasterWordForGame(
          id: TGameId
        , word rawWord: String
    ) throws
    {
        let gameOnDisk = try fetchSingleGameById(id)
        
        // TODO: despite guardLet the managed object is invalid and crahses
        // maybe use a macro from the package below:
        // https://github.com/fatbobman/ModelActorX
        //
        // or try SwiftUI redux instead
        // https://github.com/pointfreeco/swift-composable-architecture
        //
        gameOnDisk.masterCodeWord.wordText = rawWord
        gameOnDisk.currentGuessWord.wordText =
            StringUtils.buildGuessWordFor(masterWord: rawWord)
        gameOnDisk.isGameOver = false
        gameOnDisk.attemptHistory = []
        gameOnDisk.timestampLastPlayedAt = Date.now
        
        try modelContext.save()
    }
    
    public func submitCurrentGuessForGame(
        id: TGameId
    ) throws
    {
        let gameOnDisk = try fetchSingleGameById(id)
        
        gameOnDisk.timestampLastPlayedAt = .now
        
        let matchedLetterHints = GameUtils.compareWords(
              guessLetterDigits : StringUtils.stringToLetterDigits(gameOnDisk.currentGuessWord.wordText)
            , masterLetterDigits: StringUtils.stringToLetterDigits(gameOnDisk.masterCodeWord.wordText)
        )
        
        let matchAsGuess = CodeWordEntity(
              rawCodeKind: CodeWord.Kind.attempt(matches: matchedLetterHints).description
            , wordText: gameOnDisk.currentGuessWord.wordText
            , timestampLastEdited: .now
        )
        gameOnDisk.attemptHistory.append(matchAsGuess)
        
        
        gameOnDisk.currentGuessWord.wordText =
            StringUtils.buildGuessWordFor(masterWord: gameOnDisk.masterCodeWord.wordText)
        
        
        let wordLength = gameOnDisk.masterCodeWord.wordText.count
        
        let isGameOver = wordLength == (matchedLetterHints.count { $0 == .exact })
        gameOnDisk.isGameOver = isGameOver
        if (isGameOver)
        {
            try implRevealMasterCodeWord(
                  id: id
                , shouldSave: false
            )
        }
        
        try modelContext.save()
    }
    
    @discardableResult
    public func createGameWithMasterCodeWord(
        _ masterCodeText: String
    )
    throws -> TGameId
    {
        let masterCodeWord = CodeWordEntity(
              rawCodeKind: CodeWord.Kind.master(isHidden: true).description
            , wordText: masterCodeText
            , timestampLastEdited: .now
        )
        
        let whitespacesForGuess = StringUtils.buildGuessWordFor(masterWord: masterCodeText)
        let guessWord = CodeWordEntity(
            rawCodeKind: CodeWord.Kind.guess.description
          , wordText   : whitespacesForGuess
          , timestampLastEdited: .now
        )
        
        let game = GameEntity(
            masterCodeWord  : masterCodeWord
          , currentGuessWord: guessWord
        )
        modelContext.insert(game)
        
        try modelContext.save()
        return game.gameId
    }
    
    public func deleteSingleGameRecord(id: TGameId) throws
    {
        let objectToDelete = try fetchSingleGameById(id)
        modelContext.delete(objectToDelete)
        try modelContext.save()
    }
    
    public func deleteMultipleGameRecords(
        multipleIds: Array<TGameId>
    ) throws
    {
        try modelContext.delete(
              model: GameEntity.self
            , where: #Predicate
              {
                  multipleIds.contains($0.gameId)
              }
        )
        try modelContext.save()
    }
} // extension CodeWordEditActor+GameEntity

extension CodeWordEditActor
{
    fileprivate func fetchSingleWordById(_ id: TWordId) throws -> CodeWordEntity
    {
        return try modelContext.fetch(
            FetchDescriptor<CodeWordEntity>(
                predicate: #Predicate { $0.wordId == id }
            )
        ).first!
    }
    
    // MARK: - CodeWordEntity
    public func revealMasterCodeWord(
        id: TWordId
    ) throws
    {
        try implRevealMasterCodeWord(
              id: id
            , shouldSave: true
        )
    }
    
    fileprivate func implRevealMasterCodeWord(
          id: TWordId
        , shouldSave: Bool
    ) throws
    {
        let wordEntity = try fetchSingleWordById(id)

        let parsedWordKind = CodeWord.Kind(wordEntity.rawCodeKind)
        switch parsedWordKind
        {
        case .master:
            wordEntity.rawCodeKind = CodeWord.Kind.master(isHidden: false).description
            if shouldSave
            {
                try modelContext.save()
            }
            return
            
        default:
            return
        }
    }
    
    public func setLetterInWord(
          id: TWordId
        , letter: String
        , atIndex index: Int
    ) throws
    {
        try implSetLetterInWord(
              id     : id
            , letter : letter
            , atIndex: index
        )
    }
    
    public func removeLetterInWord(
          id: TWordId
        , atIndex index: Int
    ) throws
    {
        try implSetLetterInWord(
              id     : id
            , letter : " "
            , atIndex: index
        )
    }
    
    fileprivate func implSetLetterInWord(
        id: TWordId
      , letter: String
      , atIndex index: Int
    ) throws
    {
        let wordEntity = try fetchSingleWordById(id)
        let letterDigits = StringUtils.stringToLetterDigits(wordEntity.wordText)
        
        guard (0..<letterDigits.count).contains(index)
        else
        {
            return
        }

        let updatedText = StringUtils.relpaceSingleCharacter(
            in  : wordEntity.wordText
          , at  : index
          , with: letter
        )
        
        wordEntity.wordText = updatedText
        try modelContext.save()
    }
} // extension CodeWordEditActor+CodeWordEntity
