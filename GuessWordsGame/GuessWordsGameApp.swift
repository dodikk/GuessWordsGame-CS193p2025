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
    var body: some Scene
    {
        WindowGroup
        {
            GameChooserView().modelContainer(for: GameEntity.self)
        }
    }
}
