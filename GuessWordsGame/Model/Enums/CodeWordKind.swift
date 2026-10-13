//
//  CodeWordKind.swift
//  GuessWordsGame
//
//  Created by dodd on 13.10.2026.
//

import Foundation


extension CodeWord
{
    public enum Kind: Equatable
    {
        case master(isHidden: Bool)
        case guess
        case attempt(matches: [Match])
        case unknown
    }
}

