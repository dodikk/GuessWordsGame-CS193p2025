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
    // MARK: - GameEntity
    public func setMasterWordForGame(
          id: PersistentIdentifier
        , word rawWord: String
    ) throws
    {
        guard let gameOnDisk =
            // self[id, as: GameEntity.self]
            modelContext.model(for: id) as? GameEntity
        else
        {
            return
        }
        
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
        id: PersistentIdentifier
    ) throws
    {
        guard let gameOnDisk =
            // self[id, as: GameEntity.self]
            modelContext.model(for: id) as? GameEntity
        else
        {
            return
        }
        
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
    throws -> PersistentIdentifier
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
        return game.persistentModelID
    }
    
    public func deleteSingleGameRecord(id: PersistentIdentifier) throws
    {
        let objectToDelete = modelContext.model(for: id)
        modelContext.delete(objectToDelete)
        try modelContext.save()
    }
    
    public func deleteMultipleGameRecords(
        multipleIds: Array<PersistentIdentifier>
    ) throws
    {
        for singleId in multipleIds
        {
            let objectToDelete = modelContext.model(for: singleId)
            modelContext.delete(objectToDelete)
        }
        try modelContext.save()
    }
}

extension CodeWordEditActor
{
    // MARK: - CodeWordEntity
    public func revealMasterCodeWord(
        id: PersistentIdentifier
    ) throws
    {
        try implRevealMasterCodeWord(
              id: id
            , shouldSave: true
        )
    }
    
    fileprivate func implRevealMasterCodeWord(
          id: PersistentIdentifier
        , shouldSave: Bool
    ) throws
    {
        guard let wordEntity =
            // self[id, as: CodeWordEntity.self]
            modelContext.model(for: id) as? CodeWordEntity
        else
        {
            return
        }
        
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
          id: PersistentIdentifier
        , gameId: PersistentIdentifier
        , letter: String
        , atIndex index: Int
        , oldText: String
    ) throws
    {
        try implSetLetterInWord(
              id     : id
            , gameId : gameId
            , letter : letter
            , atIndex: index
            , oldText: oldText
        )
    }
    
    public func removeLetterInWord(
          id: PersistentIdentifier
        , gameId: PersistentIdentifier
        , atIndex index: Int
        , oldText: String
    ) throws
    {
        try implSetLetterInWord(
              id     : id
            , gameId : gameId
            , letter : " "
            , atIndex: index
            , oldText: oldText
        )
    }
    
    fileprivate func implSetLetterInWord(
        id: PersistentIdentifier
      , gameId: PersistentIdentifier
      , letter: String
      , atIndex index: Int
      , oldText: String
    ) throws
    {
        guard let gameEntity = modelContext.model(for: gameId) as? GameEntity
//                self[gameId, as: GameEntity.self]
        //
        //    , let wordEntity = self[id, as: CodeWordEntity.self]
        //          modelContext.model(for: id) as? CodeWordEntity
        else
        {
            print("gameEntity not found \(gameId)")
            return
        }
      
        // let letterDigits = StringUtils.stringToLetterDigits(wordEntity.wordText)
        let letterDigits = StringUtils.stringToLetterDigits(oldText)
        
        guard (0..<letterDigits.count).contains(index)
        else
        {
          // TODO: maybe more error handling here
          return
        }

        let updatedText = StringUtils.relpaceSingleCharacter(
            in  : oldText
          , at  : index
          , with: letter
        )
        
        // TODO: lookup in attempts or masterCode as well
        let guessWordEntity = gameEntity.currentGuessWord
        if guessWordEntity.persistentModelID == id
        {
            print("implSetLetterInWord() - word id equals")
            guessWordEntity.wordText = updatedText
        }
        else
        {
            print("implSetLetterInWord() - word id mismatch \n \(guessWordEntity.persistentModelID) \n \(id)")
        }
        
//        wordEntity.wordText = updatedText
          
        try modelContext.save()
    }
}
