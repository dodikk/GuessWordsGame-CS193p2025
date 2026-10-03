//
//  GameSizeRanges.swift
//  GuessWordsGame
//
//  Created by dodd on 03.10.2026.
//

import Foundation

public struct GameSizeRanges
{
    private init()
    {
        // IDLE: static methods only
    }
    
    public static let minItemsToGuess: Int = 3;
    public static let maxItemsToGuess: Int = 6;
    
    public static let minLastIndex = minItemsToGuess - 1;
    public static let maxLastIndex = maxItemsToGuess - 1;
 
    public static let defaultNewGameRange = 0...3;
    
    public static let lastIndexRange  = minLastIndex...maxLastIndex;
    public static let itemsCountRange = minItemsToGuess...maxItemsToGuess;
}
