//
//  GameSummaryView.swift
//  GuessWordsGame
//
//  Created by dodd on 06.10.2026.
//

import SwiftUI

public struct GameSummaryView: View
{
    public private(set) var game: GuessWordGameEngine
    
    public var body: some View
    {
        VStack(alignment: .leading)
        {
            let txtTimestamp = Date.FormatStyle.dateTime.format(game.timestampLastPlayedAt)
            let txtTimestampWithTitle = "Last played at: \(txtTimestamp)";

            let txtAttemptsCount = "Attempts count: \(game.numberOfAttempts)"

            Text(txtTimestampWithTitle).font(.headline)
            Text(txtAttemptsCount).font(.subheadline)
            
            if let word = game.lastAttemptedWord
            {
                CodeWordView(codeWordData: word)
            }
            else
            {
                Text("The game has no attempts yet").font(.caption)
            }
        } // VStack
    } // body
} // struct GameSummaryView

extension GameSummaryView: Hashable
{
    public static func == (
          lhs: borrowing GameSummaryView
        , rhs: borrowing GameSummaryView
    ) -> Bool
    {
        return lhs.game.id == rhs.game.id
    }
    
    public func hash(into hasher: inout Hasher)
    {
        hasher.combine(self.game.id)
    }
}

#Preview
{
    @Previewable @State var game: GuessWordGameEngine?
    
    Group
    {
        if let game
        {
            GameSummaryView(game: game)
        }
    }
    .task
    {
        game = await NewGameBuilder.newGameFor(masterWord: "HELLO")
    }
}
