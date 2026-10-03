//
//  CodeWordView.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import SwiftUI

struct CodeWordView: View
{
    // MARK: Data In
    public let codeWordData: CodeWord
    
    
    // MARK: - body
    var body: some View
    {
        HStack
        {
            ForEach(codeWordData.letterDigits.indices, id: \.self)
            {
                letterIndex in
                
                LetterView(
                      symbol: codeWordData.letterDigits[letterIndex]
                    , indicatorView:
                      {
                          indicatorView(at: letterIndex)
                      }
                )
            } // ForEach
        } // HStack
    } // body
    
    
    @ViewBuilder
    private func indicatorView(at index: Int) -> some View
    {
        switch codeWordData.kind
        {
        case .attempt(let matches):
            let indicatorColor = indicatorColor(at: index, in: matches)
            indicatorShape.foregroundColor(indicatorColor)
            
        default:
            EmptyView();
        }
    }
    
    private func indicatorColor(
          at index: Int
        , in matches: Array<Match>
    ) -> Color
    {
        guard index >= 0
            , index < matches.count
        else
        {
            return Color.clear
        }
        
        switch matches[index]
        {
        case .nomatch:
            return .red
        case .inexact:
            return .yellow
        case .exact:
            return .green
        }
    }
    
    private let indicatorShape: some View =
        Circle()
            .frame(
                  minWidth: 10
                , idealWidth: 20
                , maxWidth: 40
                , minHeight: 10
                , idealHeight: 20
                , maxHeight: 40
            )
    
    
} //CodeWordView

//
#Preview
{
    CodeWordView(
        codeWordData: CodeWord(
              letterDigits: ["U", "N", "K"]
            , kind: .unknown
        )
    )
    
    CodeWordView(
        codeWordData: CodeWord(
              letterDigits: ["Y", "E", "S"]
            , kind: .master(isHidden: true)
        )
    )
    
    CodeWordView(
        codeWordData: CodeWord(
              letterDigits: ["H", "O", "M", "E"]
            , kind: .guess
        )
    )
    
    CodeWordView(
        codeWordData: CodeWord(
              letterDigits: ["D", "O", "O", "R"] // actually "BOOK"
            , kind: .attempt(matches: [.nomatch, .exact, .exact, .nomatch])
        )
    )
    
    CodeWordView(
        codeWordData: CodeWord(
              letterDigits: ["B", "I", "L", "L"] // actually "LIME"
            , kind: .attempt(matches: [.nomatch, .exact, .inexact, .inexact])
        )
    )
}
