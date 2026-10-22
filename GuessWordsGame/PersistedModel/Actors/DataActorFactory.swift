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
      let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

      do {
        return try ModelContainer(for: schema, configurations: [modelConfiguration])
      } catch {
        fatalError("Could not create ModelContainer: \(error)")
      }
    }()

    public let previewContainer: ModelContainer = {
      let schema = Schema(CurrentScheme.models)
      let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
      do {
        return try ModelContainer(for: schema, configurations: [modelConfiguration])
      } catch {
        fatalError("Could not create ModelContainer: \(error)")
      }
    }()
}


