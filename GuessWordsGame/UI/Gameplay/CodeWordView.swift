//
//  CodeWordView.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import SwiftUI
import SwiftData

public typealias fCodewordLetterTapped = (Int) -> Void

public struct CodeWordView: View
{    
    // MARK: Data In
    public var codeWordData: CodeWord?
    {
        guard let managedWord = managedWordScalar.first
        else
        {
            return nil
        }
        
        return CodeWord(wordOnDisk: managedWord)
    }
    
    // MARK: Data Shared with Me
    @Binding
    private var selection: Int
    
    // MARK: Data Owned by Me
    @Namespace private var selectionNamespace
    
    private let letterTapped: fCodewordLetterTapped
    
    @Query
    private var managedWordScalar: [CodeWordEntity]
    
    public init(
          wordId      : TWordId
        , selection   : Binding<Int> = .constant(-1)
        , letterTapped: @escaping fCodewordLetterTapped = { _ in }
    )
    {
        self._selection   = selection
        self.letterTapped = letterTapped
        
        _managedWordScalar = Query(
            filter: #Predicate<CodeWordEntity>
            {
                $0.wordId == wordId
            }
        )
    }
    
    // MARK: - body
    public var body: some View
    {
        if let codeWordData
        {
            HStack
            {
                ForEach(codeWordData.letterDigits.indices, id: \.self)
                {
                    letterIndex in
                    
                    Button(
                        action:
                        {
                            letterTapped(letterIndex)
                        }
                        , label:
                        {
                            if codeWordData.isMasterCode && codeWordData.isHidden
                            {
                                RoundedRectangle(cornerRadius: 10)
                                    .aspectRatio(1, contentMode: .fit )
                                    .foregroundStyle(.gray)
                                    .transaction { $0.animation = nil }
                            }
                            else
                            {
                                LetterView(
                                      symbol: codeWordData.letterDigits[letterIndex]
                                    , indicatorView: { self.indicatorView(at: letterIndex) }
                                )
                                .background
                                { // selection background
                                    Group
                                    {
                                        if selection == letterIndex, codeWordData.kind == .guess
                                        {
                                            Selection.shape
                                                .foregroundStyle(Selection.color)
                                                .matchedGeometryEffect(id: "selection", in: selectionNamespace)
                                        }
                                    }
                                    .animation(.selection, value: selection)
                                    
                                } // LetterView
                            } // else
                        } // Button.label
                    ) // Button
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 80, maxHeight: 80)
                    .disabled(codeWordData.kind != .guess)
                    
                } // ForEach
            } // HStack
        }
    } // body
    
    
    @ViewBuilder
    private func indicatorView(at index: Int) -> some View
    {
        if let codeWordData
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
    }
    
    private func indicatorColor(
          at index  : Int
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
        } // switch
    }
    
    private let indicatorShape: some View =
        Circle()
            .frame(
                  width : 15
                , height: 15
            )
            .padding(.bottom, 5)
} //CodeWordView


fileprivate struct Selection
{
    static let border      : CGFloat = 5
    static let cornerRadius: CGFloat = 10
    static let color       : Color   = Color.gray(0.85)
    static let shape = RoundedRectangle(cornerRadius: cornerRadius)
}

//#Preview(traits: .swiftData)
//{
//    CodeWordView(
//        codeWordData: CodeWord(
//              word: "UNK"
//            , kind: .unknown
//        )
//    )
//    .padding(.horizontal)
//
//    CodeWordView(
//        codeWordData: CodeWord(
//              word: "YES"
//            , kind: .master(isHidden: true)
//        )
//    )
//    .padding(.horizontal)
//
//    CodeWordView(
//        codeWordData: CodeWord(
//              word: "HOME"
//            , kind: .guess
//        )
//    )
//    .padding(.horizontal)
//
//    CodeWordView(
//        codeWordData: CodeWord(
//              word: "DOOR" // actually "BOOK"
//            , kind: .attempt(matches: [.nomatch, .exact, .exact, .nomatch])
//        )
//    )
//    .padding(.horizontal)
//
//    CodeWordView(
//        codeWordData: CodeWord(
//              word: "BILL" // actually "LIME"
//            , kind: .attempt(matches: [.nomatch, .exact, .inexact, .inexact])
//        )
//    )
//    .padding(.horizontal)
//
//
//    CodeWordView(
//        codeWordData: CodeWord(
//              word: "AKKORD"
//            , kind: .attempt(matches: [.nomatch, .inexact, .inexact, .exact, .nomatch, .nomatch])
//        )
//    )
//    .padding(.horizontal)
//
//    CodeWordView(
//        codeWordData: CodeWord(
//              word: "DOG"
//            , kind: .attempt(matches: [.inexact, .exact, .inexact])
//        )
//    )
//    .padding(.horizontal)
//
//    CodeWordView(
//        codeWordData: CodeWord(
//              word: "G P" // "GAP" with an  actual gap; actually "RAP"
//            , kind: .attempt(matches: [.inexact, .nomatch, .exact])
//        )
//    )
//    .padding(.horizontal)
//    
//} // preview
