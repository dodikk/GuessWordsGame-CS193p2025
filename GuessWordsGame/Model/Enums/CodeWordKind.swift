//
//  CodeWordKind.swift
//  GuessWordsGame
//
//  Created by dodd on 13.10.2026.
//

import Foundation


extension CodeWord
{
    public enum Kind: Equatable, CustomStringConvertible
    {
        case master(isHidden: Bool)
        case guess
        case attempt(matches: [Match])
        case unknown
        
        nonisolated
        private static let _keyMaster  = "master"
        
        nonisolated
        private static let _keyGuess   = "guess"
        
        nonisolated
        private static let _keyAttempt = "attempt"
        
        nonisolated
        private static let _keyUnknown = "unknown"
        
        // MARK: - CustomStringConvertible
        nonisolated
        public init(_ rawData: String)
        {
            let normalizedData = rawData.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
            
            if (normalizedData.isEmpty)
            {
                self = .unknown
                return
            }
            if (normalizedData == Self._keyGuess)
            {
                self = .guess
                return
            }
            else if (normalizedData == Self._keyUnknown)
            {
                self = .unknown
                return
            }
            
            let rawDataTokens = normalizedData.split(separator: " ")
            guard rawDataTokens.count > 0
            else
            {
                self = .unknown
                return
            }
            
            let enumClauseNoAssoc = rawDataTokens[0]
            switch (enumClauseNoAssoc)
            {
            case Self._keyMaster:
                let rawHiddenFlag = rawDataTokens[1]
                let hiddenFlagValue: Bool = (rawHiddenFlag == "true")
                self = .master(isHidden: hiddenFlagValue)
                return
                
            case Self._keyAttempt:
                let rawMatches = rawDataTokens[1...]
                let parsedMatches =
                    rawMatches
                        .map { Match(rawValue: $0.lowercased()) }
                        .flatMap { $0 != nil ? [$0!] : [] }
                self = .attempt(matches: parsedMatches)
                return
                
            default:
                break
            }
            
            self = .unknown
            return
        }
        
        nonisolated
        public var description: String
        {
            switch self
            {
            case .master(let isHidden):
                return "\(Self._keyMaster) \(isHidden)"
                
            case .guess:
                return Self._keyGuess
                
            case .attempt(let matches):
                let matchStr = matches.map { $0.rawValue }.joined(separator: " ")
                return "\(Self._keyAttempt) \(matchStr)"
                
            case .unknown:
                return Self._keyUnknown
            }
        } // var description
        
    } // enum Kind
} // extension CodeWord

