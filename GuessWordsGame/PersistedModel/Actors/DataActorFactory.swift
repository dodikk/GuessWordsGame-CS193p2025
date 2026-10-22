//
//  DataActorFactory.swift
//  GuessWordsGame
//
//  Created by dodd on 23.10.2026.
//

import Foundation
import SwiftData
import SwiftUI


public final class DataActorFactory: Sendable
{
    // inspired by:
    // https://github.com/fatbobman/SwiftDataConcurrencyDemo/blob/main/SwiftDataConcurrencyDemo/DataProvider/Sources/DataProvider/DataProvider.swift
    //
    
    public static let shared = DataActorFactory()
    public init()
    {
    }
    
    
    public let sharedModelContainer: ModelContainer =
    {
        let schema = Schema([GameEntity.self, CodeWordEntity.self])
        let modelConfiguration = ModelConfiguration(
              schema: schema
            , isStoredInMemoryOnly: false
        )

        do
        {
            return try ModelContainer(
                  for: schema
                , configurations: [modelConfiguration]
            )
        }
        catch
        {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    public let previewContainer: ModelContainer =
    {
        let schema = Schema([GameEntity.self, CodeWordEntity.self])
        let modelConfiguration = ModelConfiguration(
              schema: schema
            , isStoredInMemoryOnly: true
        )
        do
        {
            return try ModelContainer(
                  for: schema
                , configurations: [modelConfiguration]
            )
        }
        catch
        {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    
    public func getDataActorBuilder(preview: Bool = false) ->
        @Sendable () async -> CodeWordEditActor
    {
        let container = preview ? previewContainer : sharedModelContainer
        return { CodeWordEditActor(modelContainer: container) }
    }

    public func getDataActorBuilderWithMainContext(preview: Bool = false) ->
        @Sendable @MainActor () async -> CodeWordEditActor
    {
      let container = preview ? previewContainer : sharedModelContainer
      return { CodeWordEditActor(modelContainer: container, mainActor: true) }
    }
}




public struct DataActorBuilderKey: EnvironmentKey
{
    public static let defaultValue: @Sendable () async -> CodeWordEditActor? = { nil }
}

extension EnvironmentValues
{
    public var buildDataActorBackground: @Sendable () async -> CodeWordEditActor?
    {
        get { self[DataActorBuilderKey.self] }
        set { self[DataActorBuilderKey.self] = newValue }
    }
}

public struct MainActorDataHandlerKey: EnvironmentKey
{
    public static let defaultValue: @Sendable @MainActor () async -> CodeWordEditActor? = { nil }
}

extension EnvironmentValues
{
    public var buildDataActorMain: @Sendable @MainActor () async -> CodeWordEditActor?
    {
        get { self[MainActorDataHandlerKey.self] }
        set { self[MainActorDataHandlerKey.self] = newValue }
    }
}
