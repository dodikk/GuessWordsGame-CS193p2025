//
//  GameListFilterEnum.swift
//  GuessWordsGame
//
//  Created by dodd on 13.10.2026.
//

import Foundation

extension GameListHistoryView
{
    public enum FilterOptions: CaseIterable
    {
        case all
        case onlyCompleted
        
        public var title: String
        {
            switch self
            {
            case .all:
                return "Show all"
                
            case .onlyCompleted:
                return "Only completed games"
            }
        }
    } // enum
} // extension
