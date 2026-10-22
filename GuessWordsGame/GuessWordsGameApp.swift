//
//  GuessWordsGameApp.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import SwiftUI
import SwiftData

@main
struct GuessWordsGameApp: App
{
    let dataActorFactory = DataActorFactory.shared
    
    var body: some Scene
    {
        WindowGroup
        {
            GameChooserView()
                .environment(
                   \.buildDataActorBackground
                 , dataActorFactory.getDataActorBuilder()
                )
                .environment(
                    \.buildDataActorMain
                 , dataActorFactory.getDataActorBuilderWithMainContext()
                )
        }
        .modelContainer(for: GameEntity.self)
    }
}
